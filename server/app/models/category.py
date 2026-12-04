from enum import Enum

class Category(str, Enum):
    HARDWARE = 'hardware'
    SOFTWARE = 'software'
    NETWORK  = 'network'
    ACCESSES   = 'accesses'
    OTHERS    = 'others'