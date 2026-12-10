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

    def _get_or_fail(self, id):
        occurrence = self._repository.get_by_id(id)
        if not occurrence:
            raise NotFoundError("Occurrence not found")

        return occurrence

    def get_occurrence(self, id):
        with self._lock:
            return self._get_or_fail(id)

    def delete_occurrence(self, id):
        with self._lock:
            deleted = self._repository.delete_occurrence(id)
            if not deleted:
                raise NotFoundError("occurrence not found")