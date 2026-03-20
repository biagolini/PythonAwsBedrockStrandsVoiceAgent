# Project Overview — AutoBot: Voice-Powered Used Car Sales Assistant

## What is AutoBot?

AutoBot is a real-time voice assistant that helps customers find and express interest in used cars through natural conversation. Built with the Strands Agents SDK and Amazon Nova Sonic, it demonstrates how to create an intelligent voice agent that understands what a customer is looking for, queries a car inventory, and captures purchase interest — all through speech.

## Target Audience

This project is a proof of concept and educational resource for developers interested in:

- Building voice-first AI applications with AWS
- Using the Strands Agents SDK for bidirectional audio streaming
- Integrating speech-to-speech models with backend data sources
- Understanding tool calling in voice agent architectures

## The Problem

Buying a used car online usually means filling out forms, applying filters, and scrolling through dozens of listings. This creates friction, especially for customers who don't know exactly what they want:

- "I need something big for my family, maybe an SUV or a minivan"
- "I want a reliable car with low mileage, under 20 thousand"
- "Do you have any red trucks?"

A voice assistant removes this friction by understanding intent, asking clarifying questions, and matching the customer with the right cars — just like a real salesperson would.

## The Solution

AutoBot is a voice agent that:

1. Greets the customer and asks what kind of car they are looking for
2. Understands natural language descriptions of preferences (body type, brand, budget, mileage, color)
3. Queries a car inventory stored in Amazon DynamoDB (only showing available cars)
4. Uses the Nova Sonic model's reasoning to match customer intent with car listings
5. Recommends cars with a brief spoken description
6. Captures customer interest — either for specific cars or as a general wish list so the dealership can follow up

## Car Inventory

The inventory contains approximately 30 used cars across common body types:

- Sedans (Toyota Corolla, Honda Civic, etc.)
- SUVs (Ford Explorer, Jeep Grand Cherokee, etc.)
- Minivans (Honda Odyssey, Toyota Sienna, etc.)
- Trucks (Ford F-150, Chevrolet Silverado, etc.)
- Hatchbacks (Volkswagen Golf, Mazda3, etc.)
- Coupes (Ford Mustang, Chevrolet Camaro, etc.)

Each car record includes:

- Brand, model, and year
- Body type (sedan, suv, minivan, truck, hatchback, coupe)
- Mileage and price
- Color
- Brief description of condition and features
- Availability status (available or not)

## Key Design Decisions

### Why DynamoDB instead of a vector database?

With approximately 30 cars, a full semantic search engine is unnecessary. The voice model itself acts as the semantic layer — it receives car data from DynamoDB and uses its own reasoning to match customer preferences with the right listings. This keeps the architecture simple, cost-effective, and easy to understand.

### Why two tables instead of one?

The CineBot project (the movie recommender that inspired this project) used a single table with a recommendation counter. AutoBot goes further by separating concerns:

- **Cars table**: The inventory, managed by the dealership. Cars can be marked as unavailable when sold or pending.
- **Interests table**: Customer leads captured during conversations. Each record can include specific car IDs the customer liked, a free-text description of their ideal car, and optional contact information.

This separation makes the data model cleaner and more realistic for a real-world scenario.

### Why voice instead of text?

The project demonstrates Amazon Nova Sonic's bidirectional streaming capabilities. Voice is the primary interface — the customer speaks naturally and the agent responds with speech. Text transcription is shown in the console for debugging purposes.

### Why used cars?

- Universally relatable — everyone understands car shopping
- Natural fit for conversational search (people describe cars in vague, preference-based terms)
- Demonstrates a realistic sales use case with lead capture
- Simple enough for a POC but representative of real business workflows

## Scope

This POC focuses on:

- Real-time voice interaction (speech-to-speech)
- Car recommendation through natural conversation
- Tool calling for inventory queries and interest registration
- Lead capture with optional contact information
- Local execution with minimal AWS infrastructure

Out of scope:

- User authentication or customer profiles
- Persistent conversation history across sessions
- Web or mobile frontend
- Payment processing or actual sales transactions
- Multi-language voice support (English only for this POC)
