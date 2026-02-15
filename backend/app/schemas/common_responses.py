"""Common API response schemas."""
from pydantic import BaseModel


class SuccessResponse(BaseModel):
    success: bool = True


class MessageResponse(SuccessResponse):
    message: str
