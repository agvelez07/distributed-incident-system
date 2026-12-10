from flask import Flask
from flask_cors import CORS

from .repositories.occurrence_repository import OccurrenceRepository
from .routes.occurrence_routes import occurrence_bp, init_routes
from .services.occurrence_service import OccurrenceService


def create_app():
    app = Flask(__name__)
    CORS(app)

    repository = OccurrenceRepository()
    service = OccurrenceService(repository)

    init_routes(service)
    app.register_blueprint(occurrence_bp)

    return app