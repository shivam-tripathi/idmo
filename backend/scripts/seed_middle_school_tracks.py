"""Seed middle school learning tracks into MongoDB."""
import asyncio
import sys
from datetime import datetime
from pathlib import Path

# Add backend to path
sys.path.insert(0, str(Path(__file__).parent.parent))

from app.db.mongo import connect_mongo, disconnect_mongo
from app.services.learning_track_service import LearningTrackService
from app.schemas.learning_track import LearningObjective
from app.logger import setup_logging, get_logger

setup_logging()
logger = get_logger(__name__)


async def seed_middle_school_tracks():
    """Seed middle school tracks for Class 7-8 (ages 12-14)."""
    db = await connect_mongo()
    if db is None:
        logger.error("Failed to connect to MongoDB")
        return

    service = LearningTrackService(db)

    # Track 1: Algebra Fundamentals - Class 7 (CBSE)
    track1 = {
        "slug": "class-7-math-algebra-cbse",
        "title": "Algebra Fundamentals — Class 7 (CBSE)",
        "description": "Master algebraic expressions, equations, and fundamental operations with variables.",
        "subject": "math",
        "board": "CBSE",
        "grade_level": "Class 7",
        "age_range": [12, 13],
        "objectives": [
            LearningObjective(
                objective_id="alg-var-01",
                title="Variables and Constants",
                concept="Understanding variables (x, y) as symbols representing unknown values and constants as fixed numbers",
                order=1,
                prerequisites=[],
                assessment_criteria="Child can identify variables and constants, explain difference, and use them in expressions",
                difficulty=2,
                estimated_turns=10,
                hints=[
                    "Variable changes, constant stays fixed",
                    "Use real examples like distance = speed × time",
                    "Practice writing simple expressions"
                ],
                tags=["algebra", "variables", "basics"]
            ).model_dump(mode="json"),
            LearningObjective(
                objective_id="alg-expr-02",
                title="Algebraic Expressions",
                concept="Forming and simplifying expressions like 2x + 3, 5y - 7",
                order=2,
                prerequisites=["alg-var-01"],
                assessment_criteria="Child can form expressions from word problems and simplify by combining like terms",
                difficulty=3,
                estimated_turns=15,
                hints=[
                    "Like terms have same variable and power",
                    "2x + 3x = 5x",
                    "Use real-world scenarios (cost, age problems)"
                ],
                tags=["expressions", "simplification"]
            ).model_dump(mode="json"),
            LearningObjective(
                objective_id="alg-eq-03",
                title="Simple Equations",
                concept="Solving equations like x + 5 = 12, 3y = 15",
                order=3,
                prerequisites=["alg-expr-02"],
                assessment_criteria="Child solves one-step equations correctly",
                difficulty=3,
                estimated_turns=12,
                hints=[
                    "Whatever you do to one side, do to the other",
                    "Isolate the variable",
                    "Check answer by substituting back"
                ],
                tags=["equations", "solving"]
            ).model_dump(mode="json"),
            LearningObjective(
                objective_id="alg-eq2-04",
                title="Two-Step Equations",
                concept="Solving equations like 2x + 3 = 11, 5y - 7 = 13",
                order=4,
                prerequisites=["alg-eq-03"],
                assessment_criteria="Child solves two-step equations systematically",
                difficulty=4,
                estimated_turns=15,
                hints=[
                    "Undo operations in reverse order",
                    "First add/subtract, then multiply/divide",
                    "Work backwards from answer"
                ],
                tags=["equations", "multi-step"]
            ).model_dump(mode="json"),
            LearningObjective(
                objective_id="alg-word-05",
                title="Word Problems with Algebra",
                concept="Translating word problems into algebraic equations and solving",
                order=5,
                prerequisites=["alg-eq2-04"],
                assessment_criteria="Child converts word problems to equations and solves them correctly",
                difficulty=4,
                estimated_turns=18,
                hints=[
                    "Identify what you're looking for (x = ?)",
                    "Write what you know as equation",
                    "Age, number, distance problems are common"
                ],
                tags=["word-problems", "application"]
            ).model_dump(mode="json"),
        ],
        "estimated_hours": 5.0,
        "tags": ["math", "algebra", "cbse", "class-7", "middle-school"],
        "created_by": "system",
    }

    # Track 2: Linear Equations - Class 8 (CBSE)
    track2 = {
        "slug": "class-8-math-linear-equations-cbse",
        "title": "Linear Equations in One Variable — Class 8 (CBSE)",
        "description": "Solve complex linear equations including those with fractions, decimals, and variables on both sides.",
        "subject": "math",
        "board": "CBSE",
        "grade_level": "Class 8",
        "age_range": [13, 14],
        "objectives": [
            LearningObjective(
                objective_id="lin-var-both-01",
                title="Variables on Both Sides",
                concept="Solving equations like 3x + 5 = 2x + 12",
                order=1,
                prerequisites=[],
                assessment_criteria="Child solves equations with variables on both sides",
                difficulty=3,
                estimated_turns=12,
                hints=[
                    "Move all x terms to one side",
                    "Move all constants to other side",
                    "Combine like terms"
                ],
                tags=["linear-equations", "both-sides"]
            ).model_dump(mode="json"),
            LearningObjective(
                objective_id="lin-frac-02",
                title="Equations with Fractions",
                concept="Solving equations like x/3 + 5 = 8 or (2x+1)/5 = 3",
                order=2,
                prerequisites=["lin-var-both-01"],
                assessment_criteria="Child solves linear equations involving fractions",
                difficulty=4,
                estimated_turns=15,
                hints=[
                    "Multiply both sides by LCM to clear fractions",
                    "Check denominator ≠ 0",
                    "Simplify step by step"
                ],
                tags=["fractions", "linear-equations"]
            ).model_dump(mode="json"),
            LearningObjective(
                objective_id="lin-word-03",
                title="Advanced Word Problems",
                concept="Age problems, number problems, distance-time problems using linear equations",
                order=3,
                prerequisites=["lin-frac-02"],
                assessment_criteria="Child formulates and solves word problems involving linear equations",
                difficulty=4,
                estimated_turns=18,
                hints=[
                    "Define variable clearly",
                    "Set up equation from given information",
                    "Check if answer makes sense"
                ],
                tags=["word-problems", "application"]
            ).model_dump(mode="json"),
        ],
        "estimated_hours": 4.0,
        "tags": ["math", "linear-equations", "cbse", "class-8", "middle-school"],
        "created_by": "system",
    }

    # Track 3: English Grammar & Writing - Class 7-8
    track3 = {
        "slug": "class-7-8-english-grammar-writing",
        "title": "Grammar & Composition — Class 7-8",
        "description": "Master advanced grammar concepts and develop strong writing skills.",
        "subject": "english",
        "board": "CBSE",
        "grade_level": "Class 7-8",
        "age_range": [12, 14],
        "objectives": [
            LearningObjective(
                objective_id="gram-tenses-01",
                title="Tenses Mastery",
                concept="Understanding and using all 12 tenses correctly",
                order=1,
                prerequisites=[],
                assessment_criteria="Child identifies tenses and uses them correctly in sentences",
                difficulty=3,
                estimated_turns=20,
                hints=[
                    "Present, Past, Future × Simple, Continuous, Perfect, Perfect Continuous",
                    "Practice with timeline",
                    "Focus on common errors"
                ],
                tags=["grammar", "tenses", "verbs"]
            ).model_dump(mode="json"),
            LearningObjective(
                objective_id="gram-voice-02",
                title="Active and Passive Voice",
                concept="Converting between active and passive voice",
                order=2,
                prerequisites=["gram-tenses-01"],
                assessment_criteria="Child converts sentences between active and passive voice correctly",
                difficulty=4,
                estimated_turns=15,
                hints=[
                    "Subject and object swap positions",
                    "Use 'by' for doer in passive",
                    "Verb form changes with tense"
                ],
                tags=["grammar", "voice", "sentence-structure"]
            ).model_dump(mode="json"),
            LearningObjective(
                objective_id="write-para-03",
                title="Paragraph Writing",
                concept="Writing well-structured paragraphs with topic sentence, supporting details, conclusion",
                order=3,
                prerequisites=[],
                assessment_criteria="Child writes coherent paragraphs with clear structure",
                difficulty=3,
                estimated_turns=15,
                hints=[
                    "Start with strong topic sentence",
                    "Add 3-4 supporting sentences",
                    "End with concluding sentence"
                ],
                tags=["writing", "paragraph", "composition"]
            ).model_dump(mode="json"),
            LearningObjective(
                objective_id="write-essay-04",
                title="Essay Writing Basics",
                concept="Writing structured essays with introduction, body paragraphs, and conclusion",
                order=4,
                prerequisites=["write-para-03"],
                assessment_criteria="Child writes 300-word essay with proper structure and flow",
                difficulty=4,
                estimated_turns=20,
                hints=[
                    "Introduction hooks reader, states main point",
                    "Each body paragraph = one main idea",
                    "Conclusion summarizes and leaves impact"
                ],
                tags=["writing", "essay", "composition"]
            ).model_dump(mode="json"),
        ],
        "estimated_hours": 5.5,
        "tags": ["english", "grammar", "writing", "middle-school"],
        "created_by": "system",
    }

    # Track 4: Force and Motion - Class 8 Physics (CBSE)
    track4 = {
        "slug": "class-8-science-force-motion-cbse",
        "title": "Force and Motion — Class 8 Physics (CBSE)",
        "description": "Understand fundamental physics concepts: force, friction, pressure, and laws of motion.",
        "subject": "science",
        "board": "CBSE",
        "grade_level": "Class 8",
        "age_range": [13, 14],
        "objectives": [
            LearningObjective(
                objective_id="phys-force-01",
                title="What is Force?",
                concept="Understanding force as push or pull that changes state of motion",
                order=1,
                prerequisites=[],
                assessment_criteria="Child defines force, gives examples, identifies types (contact, non-contact)",
                difficulty=2,
                estimated_turns=12,
                hints=[
                    "Push door open = force",
                    "Magnet attracts = force",
                    "Measure in Newtons (N)"
                ],
                tags=["physics", "force", "basics"]
            ).model_dump(mode="json"),
            LearningObjective(
                objective_id="phys-friction-02",
                title="Friction",
                concept="Understanding friction as force opposing motion between surfaces",
                order=2,
                prerequisites=["phys-force-01"],
                assessment_criteria="Child explains friction, its types, factors affecting it, and applications",
                difficulty=3,
                estimated_turns=15,
                hints=[
                    "Static, sliding, rolling friction",
                    "Rougher surface = more friction",
                    "Useful (brakes) and harmful (wear)"
                ],
                tags=["physics", "friction", "forces"]
            ).model_dump(mode="json"),
            LearningObjective(
                objective_id="phys-pressure-03",
                title="Pressure",
                concept="Understanding pressure = force/area and its applications",
                order=3,
                prerequisites=["phys-force-01"],
                assessment_criteria="Child calculates pressure, explains why sharp objects exert more pressure",
                difficulty=3,
                estimated_turns=12,
                hints=[
                    "P = F/A",
                    "Units: Pascal (Pa) or N/m²",
                    "Nail vs plank example"
                ],
                tags=["physics", "pressure", "calculations"]
            ).model_dump(mode="json"),
            LearningObjective(
                objective_id="phys-newton-04",
                title="Laws of Motion Intro",
                concept="Introduction to Newton's three laws of motion",
                order=4,
                prerequisites=["phys-force-01", "phys-friction-02"],
                assessment_criteria="Child states and explains all three laws with examples",
                difficulty=4,
                estimated_turns=18,
                hints=[
                    "1st: Object resists change (inertia)",
                    "2nd: F = ma",
                    "3rd: Action-reaction pairs"
                ],
                tags=["physics", "laws-of-motion", "newton"]
            ).model_dump(mode="json"),
        ],
        "estimated_hours": 4.5,
        "tags": ["science", "physics", "force", "motion", "cbse", "class-8", "middle-school"],
        "created_by": "system",
    }

    # Upsert tracks (idempotent seeding)
    for track_data in [track1, track2, track3, track4]:
        existing = await db.learning_tracks.find_one({"slug": track_data["slug"]})
        if existing:
            logger.info(f"Track already exists: {track_data['slug']}, updating...")
            await db.learning_tracks.update_one(
                {"slug": track_data["slug"]},
                {"$set": {**track_data, "updated_at": datetime.utcnow()}},
            )
        else:
            logger.info(f"Creating track: {track_data['slug']}")
            await service.create_track(track_data)

    logger.info("✓ Seeded 4 middle school learning tracks")
    await disconnect_mongo()


if __name__ == "__main__":
    asyncio.run(seed_middle_school_tracks())
