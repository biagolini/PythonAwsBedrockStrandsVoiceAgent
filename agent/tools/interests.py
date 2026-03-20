import uuid
from datetime import datetime, timezone

import boto3
from strands import tool
from config import AWS_REGION, INTERESTS_TABLE

_table = boto3.resource("dynamodb", region_name=AWS_REGION).Table(INTERESTS_TABLE)


@tool
def register_interest(contact: str, car_ids: list, ideal_car_description: str) -> str:
    """Register a customer's interest. Call this when the customer wants to be contacted about specific cars or wants to describe their ideal car for future matching.

    Args:
        contact: Phone number or email. Use empty string if the customer declines to share.
        car_ids: List of car_id values the customer is interested in. Use empty list if none.
        ideal_car_description: Free-text description of the customer's ideal car for future matching. Use empty string if not applicable.

    Returns:
        Confirmation that the interest was registered.
    """
    _table.put_item(Item={
        "interest_id": str(uuid.uuid4()),
        "contact": contact,
        "car_ids": car_ids,
        "ideal_car_description": ideal_car_description,
        "created_at": datetime.now(timezone.utc).isoformat(),
    })
    return "Interest registered successfully."
