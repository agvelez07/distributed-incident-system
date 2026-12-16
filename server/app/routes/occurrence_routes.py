from flask import Blueprint, jsonify, request

from ..services.occurrence_service import InvalidDataError, NotFoundError, ConflictError

occurrence_bp = Blueprint("occurrence", __name__)


def to_dict(o):
    return {
        "id": o.id,
        "title": o.title,
        "description": o.description,
        "category": o.category.value,
        "priority": o.priority.value,
        "status": o.status.value,
        "added_at": o.added_at.isoformat(),
        "responsible": o.responsible,
    }


@occurrence_bp.errorhandler(InvalidDataError)
def handle_invalid(error):
    return jsonify({"error": str(error)}), 400


@occurrence_bp.errorhandler(NotFoundError)
def handle_not_found(error):
    return jsonify({"error": str(error)}), 404


@occurrence_bp.errorhandler(ConflictError)
def handle_conflict(error):
    return jsonify({"error": str(error)}), 409


def get_body():
    data = request.get_json(silent=True)
    return data if isinstance(data, dict) else {}


def init_routes(service):
    @occurrence_bp.get("/occurrences/<int:occurrence_id>")
    def get_occurrence(occurrence_id):
        occurrence = service.get_occurrence(occurrence_id)
        return jsonify(to_dict(occurrence)), 200

    @occurrence_bp.post("/occurrences")
    def create_occurrence():
        data = get_body()
        occurrence = service.create_occurrence(data)
        return jsonify(to_dict(occurrence)), 201

    @occurrence_bp.put("/occurrences/<int:occurrence_id>")
    def update_occurrence(occurrence_id):
        data = get_body()
        occurrence = service.update_occurrence(occurrence_id, data)
        return jsonify(to_dict(occurrence)), 200

    @occurrence_bp.patch("/occurrences/<int:occurrence_id>/status")
    def change_status(occurrence_id):
        data = get_body()
        occurrence = service.change_status(occurrence_id, data.get("status"))
        return jsonify(to_dict(occurrence)), 200

    @occurrence_bp.patch("/occurrences/<int:occurrence_id>/responsible")
    def assign_responsible(occurrence_id):
        data = get_body()
        occurrence = service.assign_responsible(occurrence_id, data.get("responsible"))
        return jsonify(to_dict(occurrence)), 200

    @occurrence_bp.delete("/occurrences/<int:occurrence_id>")
    def delete_occurrence(occurrence_id):
        service.delete_occurrence(occurrence_id)
        return "", 204

    @occurrence_bp.get("/occurrences")
    def list_occurrences():
        occurrences = service.list_occurrences(
            status=request.args.get("status"),
            priority=request.args.get("priority"),
            category=request.args.get("category"),
        )
        return jsonify([to_dict(o) for o in occurrences]), 200

    @occurrence_bp.get("/occurrences/summary")
    def get_summary():
        return jsonify(service.get_summary()), 200