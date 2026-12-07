from threading import Lock
from ..repositories.occurrence_repository import OccurrenceRepository

class InvalidDataError(Exception):
    pass

class NotFoundError(Exception):
    pass

class ConflictError(Exception):
    pass

class OccuurenceServices:
    def __init__(self, repository: OccurrenceRepository):
        self._repository = repository
        self._lock = Lock()

    def list(self):
        with self._lock:
            return self._repository.list_all()

    def get_or_fail(self):

    def get_occurrence(self):

    def delete_occurrence(self):