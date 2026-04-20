import argparse
import asyncio
from pathlib import Path

from strands.experimental.bidi import BidiAgent, BidiAudioIO
from strands.experimental.bidi.io import BidiTextIO
from strands.experimental.bidi.models import BidiNovaSonicModel
from strands.experimental.bidi.tools import stop_conversation

from config import AWS_REGION
from tools.cars import search_cars, get_all_cars
from tools.interests import register_interest

SYSTEM_PROMPT = Path(__file__).parent.joinpath("system_prompt.md").read_text()

SUPPORTED_LANGUAGES = ["english", "spanish", "portuguese", "french", "italian", "german", "hindi"]

GREETINGS = {
    "english": "A customer just connected. Greet them warmly as AutoBot in English and ask what kind of car they are looking for.",
    "spanish": "Un cliente acaba de conectarse. Salúdalo cordialmente como AutoBot en español y pregúntale qué tipo de carro está buscando.",
    "portuguese": "Um cliente acabou de se conectar. Cumprimente-o cordialmente como AutoBot em português brasileiro e pergunte que tipo de carro ele está procurando.",
    "french": "Un client vient de se connecter. Accueillez-le chaleureusement en tant qu'AutoBot en français et demandez-lui quel type de voiture il recherche.",
    "italian": "Un cliente si è appena connesso. Accoglilo calorosamente come AutoBot in italiano e chiedigli che tipo di auto sta cercando.",
    "german": "Ein Kunde hat sich gerade verbunden. Begrüße ihn herzlich als AutoBot auf Deutsch und frage, welche Art von Auto er sucht.",
    "hindi": "एक ग्राहक अभी जुड़ा है। AutoBot के रूप में हिंदी में उनका गर्मजोशी से स्वागत करें और पूछें कि वे किस तरह की कार ढूंढ रहे हैं।",
}


def parse_args():
    parser = argparse.ArgumentParser(description="AutoBot — Voice-Powered Used Car Sales Assistant")
    parser.add_argument(
        "--language",
        type=str,
        default="english",
        choices=SUPPORTED_LANGUAGES,
        help="Language for the conversation (default: english)",
    )
    return parser.parse_args()


async def main():
    args = parse_args()
    lang = args.language.lower()

    language_instruction = f"\n\nIMPORTANT: You MUST speak and respond ONLY in {lang.capitalize()} throughout the entire conversation."
    system_prompt = SYSTEM_PROMPT + language_instruction
    greeting = GREETINGS[lang]

    # BidiNovaSonicModel defaults to amazon.nova-2-sonic-v1:0
    # Docs: https://strandsagents.com/docs/user-guide/concepts/bidirectional-streaming/quickstart/
    # AWS:  https://docs.aws.amazon.com/nova/latest/nova2-userguide/sonic-integrations.html
    model = BidiNovaSonicModel(region=AWS_REGION)

    agent = BidiAgent(
        model=model,
        tools=[search_cars, get_all_cars, register_interest, stop_conversation],
        system_prompt=system_prompt,
    )

    audio_io = BidiAudioIO()
    text_io = BidiTextIO()

    audio_in = audio_io.input()
    audio_out = audio_io.output()
    text_out = text_io.output()

    print(f"Starting AutoBot ({lang.capitalize()})...")
    await agent.start()

    try:
        await audio_in.start(agent)
        await audio_out.start(agent)
        await text_out.start(agent)

        await agent.send(greeting)

        async def forward_audio():
            while True:
                event = await audio_in()
                await agent.send(event)

        async def process_outputs():
            async for event in agent.receive():
                await asyncio.gather(audio_out(event), text_out(event))

        audio_task = asyncio.create_task(forward_audio())
        try:
            await process_outputs()
        finally:
            audio_task.cancel()

    finally:
        await audio_in.stop()
        await audio_out.stop()
        await text_out.stop()
        await agent.stop()


if __name__ == "__main__":
    asyncio.run(main())
