from ..models.occurrence import Occurrence

class OccurrenceRepository:
    def __init__(self):
        self._occurrence: dict[int, Occurrence] = {}
        self.next_id = 1

    def list_all(self):
        return list(self._occurrence.values())

    def get_by_id(self, id):
        return self._occurrence.get(id)

    def create_occurrence(self, o: Occurrence):
        o.id= self.next_id
        self._occurrence[self.next_id] = o
        self.next_id += 1
        return o

    def delete_occurrence(self, id):
        return self._occurrence.pop(id, None) is not None

    def update_occurrence(self, occurrence: Occurrence):
        if occurrence.id not in self._occurrence:
            return None

        self._occurrence[occurrence.id] = occurrence
        return occurrence