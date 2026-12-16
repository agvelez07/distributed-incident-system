from dataclasses import replace
from threading import Lock

from ..models.category import Category
from ..models.occurrence import Occurrence
from ..models.priority import Priority
from ..models.status import Status
from ..repositories.occurrence_repository import OccurrenceRepository


class InvalidDataError(Exception):
    pass


class NotFoundError(Exception):
    def __init__(self, message="Occurrence not found"):
        super().__init__(message)


class ConflictError(Exception):
    pass


ALLOWED_TRANSITIONS = {
    Status.OPEN: {Status.PROCESSING},
    Status.PROCESSING: {Status.COMPLETED},
    Status.COMPLETED: {Status.OPEN},
}


class OccurrenceService:
    def __init__(self, repository: OccurrenceRepository):
        self._repository = repository
        self._lock = Lock()

    def list_occurrences(self, status=None, priority=None, category=None):
        with self._lock:
            occurrences = self._repository.list_all()

        result = []
        for o in occurrences:
            if status and o.status != status:
                continue
            if priority and o.priority != priority:
                continue
            if category and o.category != category:
                continue
            result.append(o)
        return result

    def get_summary(self):
        with self._lock:
            occurrences = self._repository.list_all()
        summary = {"total": len(occurrences)}
        for status in Status:
            summary[status.value] = sum(1 for o in occurrences if o.status == status)
        return summary

    def get_occurrence(self, occurrence_id):
        with self._lock:
            return self._get_or_fail(occurrence_id)

    def create_occurrence(self, data):
        title, description, category, priority = self._validate_fields(data)
        with self._lock:
            occurrence = Occurrence(id=0, title=title, description=description,
                                    category=category, priority=priority)
            return self._repository.create_occurrence(occurrence)

    def update_occurrence(self, occurrence_id, data):
        title, description, category, priority = self._validate_fields(data)
        with self._lock:
            current = self._get_or_fail(occurrence_id)
            updated = replace(current, title=title, description=description,
                              category=category, priority=priority)
            self._repository.update_occurrence(updated)
            return updated

    def change_status(self, occurrence_id, new_status):
        try:
            new_status = Status(new_status)
        except ValueError:
            raise InvalidDataError("Invalid status")
        with self._lock:
            current = self._get_or_fail(occurrence_id)
            if new_status not in ALLOWED_TRANSITIONS[current.status]:
                raise ConflictError("Invalid status transition")
            if new_status == Status.COMPLETED and not current.responsible:
                raise ConflictError("A responsible is required to complete")
            updated = replace(current, status=new_status)
            self._repository.update_occurrence(updated)
            return updated

    def assign_responsible(self, occurrence_id, name):
        if not isinstance(name, str) or not name.strip():
            raise InvalidDataError("Responsible name is required")
        with self._lock:
            current = self._get_or_fail(occurrence_id)
            updated = replace(current, responsible=name.strip())
            self._repository.update_occurrence(updated)
            return updated

    def delete_occurrence(self, occurrence_id):
        with self._lock:
            deleted = self._repository.delete_occurrence(occurrence_id)
            if not deleted:
                raise NotFoundError()

    def _get_or_fail(self, occurrence_id):
        occurrence = self._repository.get_by_id(occurrence_id)
        if occurrence is None:
            raise NotFoundError()
        return occurrence

    def _validate_fields(self, data):
        title = data.get("title")
        description = data.get("description")
        if not isinstance(title, str) or not isinstance(description, str) \
                or not title.strip() or not description.strip():
            raise InvalidDataError("Title and description are required")
        try:
            category = Category(data.get("category"))
            priority = Priority(data.get("priority"))
        except ValueError:
            raise InvalidDataError("Invalid category or priority")
        return title, description, category, priority

