# AutoBot — Voice Agent

The voice agent application. Captures audio from the microphone, streams it to Amazon Nova Sonic via a bidirectional WebSocket, and plays the model's voice response through the speakers. The text transcript is printed to the console for debugging.

## Files

| File | Description |
|------|-------------|
| `main.py` | Entry point — sets up the BidiAgent, audio I/O, and sends the initial greeting |
| `config.py` | AWS region, DynamoDB table names, and GSI name |
| `system_prompt.md` | Agent persona and behavior rules (editable without code changes) |
| `tools/cars.py` | DynamoDB tools: `search_cars`, `get_all_cars` |
| `tools/interests.py` | DynamoDB tool: `register_interest` |

## Tools

| Tool | Trigger | DynamoDB Operation |
|------|---------|--------------------|
| `search_cars(body_type)` | Customer asks for a specific body type | Query on `body-type-index` GSI, filtered to available only |
| `get_all_cars()` | Vague description, brand request, or full inventory needed | Scan with available filter (~30 items) |
| `register_interest(contact, car_ids, ideal_car_description)` | Customer wants to be contacted or save preferences | PutItem with UUID + timestamp |
| `stop_conversation` | Customer says goodbye | Ends the session |

## Setup

```bash
# macOS: install portaudio
brew install portaudio

# Create virtual environment
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

## Running

```bash
export AWS_PROFILE=your-aws-profile
python main.py
```

### Language Support

The agent supports multiple languages through the `--language` CLI argument:

```bash
python main.py                       # English (default)
python main.py --language spanish    # Spanish
python main.py --language portuguese # Portuguese
python main.py --language french     # French
python main.py --language italian    # Italian
python main.py --language german     # German
python main.py --language hindi      # Hindi
```

The flag controls two things: the greeting message (written in the target language) and a language instruction appended to the system prompt that keeps the model in the chosen language throughout the conversation.

Use headphones to prevent audio feedback. Nova Sonic sessions timeout after ~8 minutes — restart the script if the connection drops.

## Customizing

Edit `system_prompt.md` to change the agent's personality, body type mappings, or conversation rules. No Python changes needed.
