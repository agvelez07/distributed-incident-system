from enum import Enum

class Status(str, Enum):
    OPEN = 'open'
    PROCESSING  = 'processing'
    COMPLETED = 'completed'