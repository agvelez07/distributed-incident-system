from dataclasses import dataclass, field
from datetime import datetime, timezone

from .status import Status
from .priority import Priority
from .category import Category

@dataclass
class Occurrence:
    id: int
    title: str
    description: str
    category: Category
    priority: Priority
    status: Status = Status.OPEN
    added_at: datetime = field(default_factory=lambda: datetime.now(timezone.utc))
    responsible: str | None = None