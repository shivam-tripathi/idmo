"""Unit tests for AssessmentService."""
import pytest
from unittest.mock import AsyncMock, MagicMock
from app.services.assessment_service import AssessmentService


@pytest.fixture
def assessment_service_no_db():
    """Create an AssessmentService without database."""
    return AssessmentService(db=None)


@pytest.fixture
def assessment_service_with_mock_db():
    """Create an AssessmentService with mocked database."""
    mock_db = MagicMock()
    service = AssessmentService(db=mock_db)
    return service


class TestAssessmentServiceWithoutDB:
    """Test AssessmentService behavior when DB is None."""

    @pytest.mark.asyncio
    async def test_get_assessment_returns_none(self, assessment_service_no_db):
        """get_assessment() should return None when DB is None."""
        assessment = await assessment_service_no_db.get_assessment("assessment123")
        assert assessment is None

    @pytest.mark.asyncio
    async def test_create_assessment_returns_none(self, assessment_service_no_db):
        """create_assessment() should return None when DB is None."""
        data = {"session_id": "session123", "score": 85}
        assessment = await assessment_service_no_db.create_assessment(data)
        assert assessment is None

    @pytest.mark.asyncio
    async def test_update_assessment_returns_none(self, assessment_service_no_db):
        """update_assessment() should return None when DB is None."""
        assessment = await assessment_service_no_db.update_assessment("assessment123", {"score": 90})
        assert assessment is None

    @pytest.mark.asyncio
    async def test_get_session_assessments_returns_empty_list(self, assessment_service_no_db):
        """get_session_assessments() should return empty list when DB is None."""
        assessments = await assessment_service_no_db.get_session_assessments("session123")
        assert len(assessments) == 0

    @pytest.mark.asyncio
    async def test_get_child_assessments_returns_empty_list(self, assessment_service_no_db):
        """get_child_assessments() should return empty list when DB is None."""
        assessments = await assessment_service_no_db.get_child_assessments("child123")
        assert len(assessments) == 0


class TestAssessmentServiceWithMockDB:
    """Test AssessmentService database operations."""

    @pytest.mark.asyncio
    async def test_get_assessment_queries_database(self, assessment_service_with_mock_db):
        """get_assessment() should query database when available."""
        mock_db = assessment_service_with_mock_db.db
        mock_db.assessments.find_one = AsyncMock(
            return_value={
                "id": "assessment_001",
                "session_id": "session123",
                "score": 85,
                "feedback": "Good job!",
                "created_at": "2024-01-01T00:00:00Z"
            }
        )

        assessment = await assessment_service_with_mock_db.get_assessment("assessment_001")
        assert assessment is not None
        assert assessment.score == 85
        mock_db.assessments.find_one.assert_called_once()

    @pytest.mark.asyncio
    async def test_create_assessment_inserts_into_database(self, assessment_service_with_mock_db):
        """create_assessment() should insert into database."""
        mock_db = assessment_service_with_mock_db.db
        mock_db.assessments.insert_one = AsyncMock()

        data = {"session_id": "session123", "score": 85, "feedback": "Good"}

        assessment = await assessment_service_with_mock_db.create_assessment(data)
        assert assessment is not None
        assert assessment.score == 85
        mock_db.assessments.insert_one.assert_called_once()

    @pytest.mark.asyncio
    async def test_update_assessment_updates_database(self, assessment_service_with_mock_db):
        """update_assessment() should update database record."""
        mock_db = assessment_service_with_mock_db.db
        mock_db.assessments.find_one_and_update = AsyncMock(
            return_value={
                "id": "assessment_001",
                "session_id": "session123",
                "score": 90,
                "feedback": "Good job!",
                "created_at": "2024-01-01T00:00:00Z"
            }
        )

        assessment = await assessment_service_with_mock_db.update_assessment("assessment_001", {"score": 90})
        assert assessment is not None
        assert assessment.score == 90
        mock_db.assessments.find_one_and_update.assert_called_once()

    @pytest.mark.asyncio
    async def test_get_session_assessments_queries_database(self, assessment_service_with_mock_db):
        """get_session_assessments() should query database for session assessments."""
        mock_db = assessment_service_with_mock_db.db
        mock_db.assessments.find.return_value.sort.return_value.to_list = AsyncMock(
            return_value=[
                {
                    "id": "assessment_001",
                    "session_id": "session123",
                    "score": 85,
                    "feedback": "Good job!",
                    "created_at": "2024-01-01T00:00:00Z"
                }
            ]
        )

        assessments = await assessment_service_with_mock_db.get_session_assessments("session123")
        assert len(assessments) == 1
        assert assessments[0].score == 85
        mock_db.assessments.find.assert_called_once()

    @pytest.mark.asyncio
    async def test_get_child_assessments_queries_database(self, assessment_service_with_mock_db):
        """get_child_assessments() should query database for child assessments."""
        mock_db = assessment_service_with_mock_db.db
        mock_db.assessments.find.return_value.sort.return_value.to_list = AsyncMock(
            return_value=[
                {
                    "id": "assessment_001",
                    "child_id": "child123",
                    "score": 85,
                    "feedback": "Good job!",
                    "created_at": "2024-01-01T00:00:00Z"
                }
            ]
        )

        assessments = await assessment_service_with_mock_db.get_child_assessments("child123")
        assert len(assessments) == 1
        assert assessments[0].score == 85
        mock_db.assessments.find.assert_called_once()
