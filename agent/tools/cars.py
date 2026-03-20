import boto3
from strands import tool
from config import AWS_REGION, CARS_TABLE, BODY_TYPE_INDEX

_table = boto3.resource("dynamodb", region_name=AWS_REGION).Table(CARS_TABLE)

FIELDS = "car_id, brand, model, #y, body_type, mileage, price, color, description"
EXPR_NAMES = {"#y": "year"}
AVAILABLE_FILTER = "available = :av"
AVAILABLE_VALUE = {":av": "yes"}


@tool
def search_cars(body_type: str) -> str:
    """Search available cars by body type. Use when the customer asks for a specific type like sedan, suv, minivan, truck, hatchback, or coupe.

    Args:
        body_type: The body type to search for (sedan, suv, minivan, truck, hatchback, coupe).

    Returns:
        A list of available cars matching the body type, or a message if none found.
    """
    resp = _table.query(
        IndexName=BODY_TYPE_INDEX,
        KeyConditionExpression="body_type = :bt",
        FilterExpression=AVAILABLE_FILTER,
        ExpressionAttributeValues={":bt": body_type.lower(), **AVAILABLE_VALUE},
        ExpressionAttributeNames=EXPR_NAMES,
        ProjectionExpression=FIELDS,
    )
    items = resp.get("Items", [])
    if not items:
        return f"No available cars found for body type '{body_type}'. Available types: sedan, suv, minivan, truck, hatchback, coupe."
    return str(items)


@tool
def get_all_cars() -> str:
    """Get all available cars from the inventory. Use when the customer describes preferences without specifying a body type, mentions a brand, or when you need to search across the full inventory.

    Returns:
        The complete list of available cars.
    """
    resp = _table.scan(
        FilterExpression=AVAILABLE_FILTER,
        ExpressionAttributeValues=AVAILABLE_VALUE,
        ExpressionAttributeNames=EXPR_NAMES,
        ProjectionExpression=FIELDS,
    )
    return str(resp.get("Items", []))
