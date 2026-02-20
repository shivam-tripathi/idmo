"""Unit tests for AcademicAssessmentService."""
import pytest
from unittest.mock import AsyncMock, MagicMock
from app.services.academic_assessment_service import AcademicAssessmentService


@pytest.fixture
def academic_assessment_service_no_db():
    """Create an AcademicAssessmentService without database."""
    return AcademicAssessmentService(db=None)


@pytest.fixture
def academic_assessment_service_with_mock_db():
    """Create an AcademicAssessmentService with mocked database."""
    mock_db = MagicMock()
    service = AcademicAssessmentService(db=mock_db)
    return service


class TestAcademicAssessmentServiceWithoutDB:
    """Test AcademicAssessmentService behavior when DB is None."""

    @pytest.mark.asyncio
    async def test_get_assessment_returns_none(self, academic_assessment_service_no_db):
        """get_assessment() should return None when DB is None."""
        assessment = await academic_assessment_service_no_db.get_assessment("assessment123")
        assert assessment is None

    @pytest.mark.asyncio
    async def test_create_assessment_returns_none(self, academic_assessment_service_no_db):
        """create_assessment() should return None when DB is None."""
        data = {"session_id": "session123", "subject": "math", "score": 85}
        assessment = await academic_assessment_service_no_db.create_assessment(data)
        assert assessment is None

    @pytest.mark.asyncio
    async def test_update_assessment_returns_none(self, academic_assessment_service_no_db):
        """update_assessment() should return None when DB is None."""
        assessment = await academic_assessment_service_no_db.update_assessment("assessment123", {"score": 90})
        assert assessment is None

    @pytest.mark.asyncio
    async def test_get_subject_assessments_returns_empty_list(self, academic_assessment_service_no_db):
        """get_subject_assessments() should return empty list when DB is None."""
        assessments = await academic_assessment_service_no_db.get_subject_assessments("child123", "math")
        assert len(assessments) == 0

    @pytest.mark.asyncio
    async def test_get_child_subject_progress_returns_empty_list(self, academic_assessment_service_no_db):
        """get_child_subject_progress() should return empty list when DB is None."""
        progress = await academic_assessment_service_no_db.get_child_subject_progress("child123", "math")
        assert len(progress) == 0


class TestAcademicAssessmentServiceWithMockDB:
    """Test AcademicAssessmentService database operations."""

    @pytest.mark.asyncio
    async def test_get_assessment_queries_database(self, academic_assessment_service_with_mock_db):
        """get_assessment() should query database when available."""
        mock_db = academic_assessment_service_with_mock_db.db
        mock_db.assessments.find_one = AsyncMock(
            return_value={
                "id": "assessment_001",
                "session_id": "session123",
                "subject": "math",
                "score": 85,
                "feedback": "Good job!",
                "created_at": "2024-01-01T00:00:00Z"
            }
        )

        assessment = await academic_assessment_service_with_mock_db.get_assessment("assessment_001")
        assert assessment is not None
        assert assessment.subject == "math"
        assert assessment.score == 85
        mock_db.assessments.find_one.assert_called_once()

    @pytest.mark.asyncio
    async def test_create_assessment_inserts_into_database(self, academic_assessment_service_with_mock_db):
        """create_assessment() should insert into database."""
        mock_db = academic_assessment_service_with_mock_db.db
        mock_db.assessments.insert_one = AsyncMock()

        data = {"session_id": "session123", "subject": "math", "score": 85, "feedback": "Good"}

        assessment = await academic_assessment_service_with_mock_db.create_assessment(data)
        assert assessment is not None
        assert assessment.subject == "math"
        assert assessment.score == 85
        mock_db.assessments.insert_one.assert_called_once()

    @pytest.mark.asyncio
    async def test_update_assessment_updates_database(self, academic_assessment_service_with_mock_db):
        """update_assessment() should update database record."""
        mock_db = academic_assessment_service_with_mock_db.db
        mock_db.assessments.find_one_and_update = AsyncMock(
            return_value={
                "id": "assessment_001",
                "session_id": "session123",
                "subject": "math",
                "score": 90,
                "feedback": "Good job!",
                "created_at": "2024-01-01T00:00:00Z"
            }
        )

        assessment = await academic_assessment_service_with_mock_db.update_assessment("assessment_001", {"score": 90})
        assert assessment is not None
        assert assessment.score == 90
        mock_db.assessments.find_one_and_update.assert_called_once()

    @pytest.mark.asyncio
    async def test_get_subject_assessments_queries_database(self, academic_assessment_service_with_mock_db):
        """get_subject_assessments() should query database for subject assessments."""
        mock_db = academic_assessment_service_with_mock_db.db
        mock_db.assessments.find.return_value.sort.return_value.to_list = AsyncMock(
            return_value=[
                {
                    "id": "assessment_001",
                    "child_id": "child123",
                    "subject": "math",
                    "score": 85,
                    "feedback": "Good job!",
                    "created_at": "2024-01-01T00:00:00Z"
                }
            ]
        )

        assessments = await academic_assessment_service_with_mock_db.get_subject_assessments("child123", "math")
        assert len(assessments) == 1
        assert assessments[0].subject == "math"
        mock_db.assessments.find.assert_called_once()

    @pytest.mark.asyncio
    async def test_get_child_subject_progress_queries_database(self, academic_assessment_service_with_mock_db):
        """get_child_subject_progress() should query database for subject progress."""
        mock_db = academic_assessment_service_with_mock_db.db
        mock_db.assessments.aggregate = AsyncMock(
            return_value=[
                {"date": "2024-01-01", "avg_score": 85, "count": 3}
            ]
        )

        progress = await academic_assessment_service_with_mock_db.get_child_subject_progress("child123", "math")
        assert len(progress) == 1
        assert progress[0]["avg_score"] == 85
        mock_db.assessments.aggregate.assert_called_once()
