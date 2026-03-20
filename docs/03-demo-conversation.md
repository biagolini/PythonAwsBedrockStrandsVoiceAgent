# Demo — Sample Conversations

This document simulates complete interactions with AutoBot.
Use it as a guide when testing the agent. Speak the **Customer** lines into the microphone.
The agent's responses will vary due to model randomness — the **AutoBot** lines below are approximate.

---

## Scenario 1 — Body Type Search with Interest Registration

The customer wants a family vehicle and registers interest in a specific car.

**AutoBot** *(automatic greeting)*:
> Hi! I'm AutoBot, your used car assistant. I can help you find the perfect car from our inventory. What kind of vehicle are you looking for today?

**Customer**:
> I need a minivan for my family. We have three kids, so space is important.

**AutoBot** *(calls search_cars with body_type="minivan")*:
> I have some great options for you! There's a 2021 Honda Odyssey with about 35,000 miles, priced at $32,000. It's in excellent condition with leather seats and a rear entertainment system. I also have a 2019 Toyota Sienna with 48,000 miles at $28,500 — it comes with all-wheel drive, which is great if you deal with snow. Would you like to hear more about either of these?

**Customer**:
> The Honda Odyssey sounds nice. What color is it?

**AutoBot**:
> The Odyssey is white. It's a really clean-looking vehicle. With only 35,000 miles on a 2021 model, it's practically like new. Would you like to schedule a visit to see it, or can I help you with anything else?

**Customer**:
> I'm definitely interested. Can you save that for me?

**AutoBot**:
> Of course! Would you like to leave a phone number or email so our team can reach out to you?

**Customer**:
> Sure, my email is <email>.

**AutoBot** *(calls register_interest with contact="<email>", car_ids=["honda_odyssey_2021_001"], ideal_car_description="")*:
> Done! I've registered your interest in the 2021 Honda Odyssey and saved your email. Our team will be in touch soon. Is there anything else I can help with?

**Customer**:
> No, that's all. Thanks!

**AutoBot**:
> You're welcome! Good luck with the car search. Bye!

---

## Scenario 2 — Vague Description Search

The customer describes what they want without specifying a body type.

**AutoBot** *(automatic greeting)*:
> Hi! I'm AutoBot, your used car assistant. I can help you find the perfect car from our inventory. What kind of vehicle are you looking for today?

**Customer**:
> I want something reliable for my daily commute. Nothing too big, good on gas, and under 20 thousand if possible.

**AutoBot** *(calls get_all_cars)*:
> Based on what you're describing, I'd recommend a sedan. I have a 2020 Toyota Corolla with 28,000 miles priced at $18,500. Corollas are known for being incredibly reliable and fuel-efficient. I also have a 2019 Honda Civic with 35,000 miles at $17,800 — another excellent commuter car. Both are well within your budget. What do you think?

**Customer**:
> I like the Corolla. But do you have anything with even lower mileage?

**AutoBot**:
> Let me check... I do have a 2022 Hyundai Elantra with only 15,000 miles, but it's priced at $21,000, which is slightly above your budget. It's practically brand new though. Would you like to consider it, or would you prefer to stick with the Corolla at $18,500?

**Customer**:
> The Corolla is fine. I'll go with that one.

**AutoBot**:
> Great choice! Would you like to leave your contact information so our team can set up a test drive?

**Customer**:
> No, I'd rather not. I'll just come by the dealership this weekend.

**AutoBot** *(calls register_interest with contact="", car_ids=["toyota_corolla_2020_001"], ideal_car_description="")*:
> No problem at all! I've noted your interest in the 2020 Toyota Corolla. We're open on weekends, so feel free to stop by anytime. Is there anything else?

**Customer**:
> That's it, bye!

**AutoBot**:
> See you this weekend! Goodbye!

---

## Scenario 3 — No Match Found, Ideal Car Description

The customer wants something specific that isn't currently in the inventory.

**AutoBot** *(automatic greeting)*:
> Hi! I'm AutoBot, your used car assistant. I can help you find the perfect car from our inventory. What kind of vehicle are you looking for today?

**Customer**:
> I'm looking for a blue SUV, something like a Toyota RAV4, under 25 thousand dollars and with less than 40 thousand miles.

**AutoBot** *(calls get_all_cars)*:
> I checked our full inventory, and unfortunately I don't have a blue RAV4 that matches all your criteria right now. I do have a 2020 Ford Explorer in blue with 42,000 miles at $27,500, but that's a bit above your budget and mileage preference. Would you like to hear about it anyway, or would you prefer something else?

**Customer**:
> No, I really have my heart set on a RAV4. Or maybe a Honda CR-V. Something in that size range.

**AutoBot**:
> I understand! Here's what I can do — I can save a description of exactly what you're looking for, and our team will notify you as soon as a matching car comes into our inventory. Would that work for you?

**Customer**:
> Yes, that would be great!

**AutoBot**:
> Perfect. So I'll note that you're looking for a blue compact SUV, like a RAV4 or CR-V, under $25,000 with less than 40,000 miles. Would you like to leave a phone number or email for us to reach you?

**Customer**:
> Yes, my phone number is <phone number>.

**AutoBot** *(calls register_interest with contact="<phone number>", car_ids=[], ideal_car_description="Blue compact SUV, preferably Toyota RAV4 or Honda CR-V, under $25,000, less than 40,000 miles")*:
> All set! I've saved your preferences and phone number. As soon as we get a car that matches what you're looking for, our team will give you a call. Is there anything else I can help with?

**Customer**:
> No, that's everything. Thank you!

**AutoBot**:
> You're welcome! We'll be in touch. Goodbye!

---

## Scenario 4 — Multiple Interests (Specific Cars + Ideal Description)

The customer likes some cars but also wants to be notified about future inventory.

**AutoBot** *(automatic greeting)*:
> Hi! I'm AutoBot, your used car assistant. I can help you find the perfect car from our inventory. What kind of vehicle are you looking for today?

**Customer**:
> I'm looking for a truck. Something I can use for work and weekend trips.

**AutoBot** *(calls search_cars with body_type="truck")*:
> I have a few trucks available! There's a 2019 Ford F-150 with 52,000 miles at $29,000 — it's a workhorse with a great towing capacity. I also have a 2020 Chevrolet Silverado with 38,000 miles at $33,500, which comes with a crew cab and plenty of room. And there's a 2018 Ram 1500 with 61,000 miles at $25,000 — the most affordable option. Which one catches your eye?

**Customer**:
> I like the F-150 and the Silverado. But honestly, what I really want is a Toyota Tacoma. Do you have one?

**AutoBot**:
> I don't have a Tacoma in stock right now, unfortunately. But I can register your interest in both the F-150 and the Silverado, and also note that you'd love a Tacoma if one comes in. That way our team can follow up on all fronts. Sound good?

**Customer**:
> Yes, perfect. My email is <email>.

**AutoBot** *(calls register_interest with contact="<email>", car_ids=["ford_f150_2019_001", "chevrolet_silverado_2020_001"], ideal_car_description="Toyota Tacoma, any year, for work and weekend use")*:
> Done! I've saved your interest in the F-150 and the Silverado, plus a note about the Tacoma. Our team will reach out to you at your email. Anything else?

**Customer**:
> No, that's all. Thanks a lot!

**AutoBot**:
> Happy to help! Good luck with the truck search. Bye!

---

## Tools Called Across Scenarios

| Scenario | Tool | Parameters | Purpose |
|----------|------|-----------|---------|
| 1 | `search_cars` | `body_type="minivan"` | Filter minivans |
| 1 | `register_interest` | `contact="<email>"`, `car_ids=["honda_odyssey_2021_001"]` | Capture lead with specific car |
| 2 | `get_all_cars` | — | Full inventory for vague description |
| 2 | `register_interest` | `contact=""`, `car_ids=["toyota_corolla_2020_001"]` | Capture lead without contact info |
| 3 | `get_all_cars` | — | Full inventory to check for match |
| 3 | `register_interest` | `contact="<phone number>"`, `car_ids=[]`, `ideal_car_description="Blue compact SUV..."` | Capture wish list for future matching |
| 4 | `search_cars` | `body_type="truck"` | Filter trucks |
| 4 | `register_interest` | `contact="<email>"`, `car_ids=[...]`, `ideal_car_description="Toyota Tacoma..."` | Capture both specific cars and wish list |

## What These Scenarios Demonstrate

- **Scenario 1**: Body-type filtering, detailed car information, and interest registration with contact info
- **Scenario 2**: Vague preference matching (the model identifies "reliable, good on gas, under 20k" as a sedan), interest registration without contact info
- **Scenario 3**: Handling no-match situations gracefully, capturing an ideal car description for future follow-up
- **Scenario 4**: Combined interest — specific cars from inventory plus a wish list for a car not currently available
- **All scenarios**: Automatic greeting, natural sales conversation flow, optional contact capture, and graceful conversation ending
