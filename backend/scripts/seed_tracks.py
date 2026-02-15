"""Seed starter learning tracks into MongoDB."""
import asyncio
import sys
from pathlib import Path

# Add backend to path
sys.path.insert(0, str(Path(__file__).parent.parent))

from app.db.mongo import connect_mongo, disconnect_mongo
from app.services.learning_track_service import LearningTrackService
from app.schemas.learning_track import LearningObjective
from app.logger import setup_logging, get_logger

setup_logging()
logger = get_logger(__name__)


async def seed_tracks():
    """Seed the 3 starter tracks."""
    db = await connect_mongo()
    if db is None:
        logger.error("Failed to connect to MongoDB")
        return

    service = LearningTrackService(db)

    # Track 1: Fractions - Class 4 (CBSE)
    track1 = {
        "slug": "class-4-math-fractions-cbse",
        "title": "Fractions — Class 4 (CBSE)",
        "description": "Master the fundamentals of fractions including types, equivalents, comparing, and basic operations.",
        "subject": "math",
        "board": "CBSE",
        "grade_level": "Class 4",
        "age_range": [8, 10],
        "objectives": [
            LearningObjective(
                objective_id="frac-what-01",
                title="What is a Fraction",
                concept="Understanding that a fraction represents parts of a whole",
                order=1,
                prerequisites=[],
                assessment_criteria="Child can explain what a fraction is and identify numerator/denominator",
                difficulty=1,
                estimated_turns=8,
                hints=[
                    "Use pizza or pie examples",
                    "Visual representations help",
                    "Start with halves and quarters"
                ],
                tags=["basics", "introduction"]
            ).model_dump(mode="json"),
            LearningObjective(
                objective_id="frac-types-02",
                title="Types of Fractions",
                concept="Understanding proper, improper, and mixed fractions",
                order=2,
                prerequisites=["frac-what-01"],
                assessment_criteria="Child can identify and convert between proper, improper, and mixed fractions",
                difficulty=2,
                estimated_turns=12,
                hints=[
                    "Use number line visualizations",
                    "Practice with real-world examples",
                    "Compare to whole numbers"
                ],
                tags=["types", "classification"]
            ).model_dump(mode="json"),
            LearningObjective(
                objective_id="frac-equiv-03",
                title="Equivalent Fractions",
                concept="Understanding that 1/2 = 2/4 = 3/6 — same value, different representation",
                order=3,
                prerequisites=["frac-what-01"],
                assessment_criteria="Child correctly identifies 2+ equivalent fractions",
                difficulty=2,
                estimated_turns=10,
                hints=[
                    "Use visual fraction bars",
                    "Multiply/divide numerator and denominator by same number",
                    "Pizza slices metaphor"
                ],
                tags=["equivalence", "comparison"]
            ).model_dump(mode="json"),
            LearningObjective(
                objective_id="frac-compare-04",
                title="Comparing Fractions",
                concept="Determining which fraction is larger or smaller",
                order=4,
                prerequisites=["frac-equiv-03"],
                assessment_criteria="Child can correctly compare fractions with same/different denominators",
                difficulty=3,
                estimated_turns=12,
                hints=[
                    "Start with same denominators",
                    "Use common denominators method",
                    "Visual comparison with shapes"
                ],
                tags=["comparison", "ordering"]
            ).model_dump(mode="json"),
            LearningObjective(
                objective_id="frac-add-05",
                title="Adding Fractions (Same Denominator)",
                concept="Adding fractions when denominators are the same",
                order=5,
                prerequisites=["frac-what-01", "frac-types-02"],
                assessment_criteria="Child can correctly add 3+ fraction pairs with same denominators",
                difficulty=2,
                estimated_turns=10,
                hints=[
                    "Add numerators, keep denominator",
                    "Use visual aids",
                    "Simplify answers"
                ],
                tags=["addition", "operations"]
            ).model_dump(mode="json"),
            LearningObjective(
                objective_id="frac-sub-06",
                title="Subtracting Fractions (Same Denominator)",
                concept="Subtracting fractions when denominators are the same",
                order=6,
                prerequisites=["frac-add-05"],
                assessment_criteria="Child can correctly subtract 3+ fraction pairs with same denominators",
                difficulty=2,
                estimated_turns=10,
                hints=[
                    "Subtract numerators, keep denominator",
                    "Check if result can be simplified",
                    "Practice with real scenarios"
                ],
                tags=["subtraction", "operations"]
            ).model_dump(mode="json"),
        ],
        "estimated_hours": 4.5,
        "tags": ["math", "fractions", "cbse", "class-4"],
        "created_by": "system",
    }

    # Track 2: Reading Comprehension (Age 7-8)
    track2 = {
        "slug": "reading-comprehension-age-7-8",
        "title": "Reading Comprehension (Age 7-8)",
        "description": "Build core reading comprehension skills: main idea, characters, sequencing, predictions, and emotions.",
        "subject": "english",
        "board": None,
        "grade_level": "Age 7-8",
        "age_range": [7, 8],
        "objectives": [
            LearningObjective(
                objective_id="read-main-01",
                title="Finding the Main Idea",
                concept="Identifying what a story or passage is mainly about",
                order=1,
                prerequisites=[],
                assessment_criteria="Child can state the main idea of a short passage in one sentence",
                difficulty=2,
                estimated_turns=10,
                hints=[
                    "Ask: What is this mostly about?",
                    "Distinguish main idea from details",
                    "Use short, simple passages first"
                ],
                tags=["comprehension", "main-idea"]
            ).model_dump(mode="json"),
            LearningObjective(
                objective_id="read-char-02",
                title="Understanding Characters",
                concept="Identifying character traits, feelings, and motivations",
                order=2,
                prerequisites=[],
                assessment_criteria="Child can describe a character's traits and explain why they acted a certain way",
                difficulty=2,
                estimated_turns=12,
                hints=[
                    "Focus on what character says and does",
                    "Ask: How would you feel?",
                    "Connect to child's experiences"
                ],
                tags=["characters", "inference"]
            ).model_dump(mode="json"),
            LearningObjective(
                objective_id="read-seq-03",
                title="Sequencing Events",
                concept="Ordering story events: what happened first, next, last",
                order=3,
                prerequisites=[],
                assessment_criteria="Child can correctly sequence 4+ story events",
                difficulty=1,
                estimated_turns=8,
                hints=[
                    "Use signal words: first, then, next, finally",
                    "Ask: What happened before this?",
                    "Act it out if needed"
                ],
                tags=["sequence", "story-structure"]
            ).model_dump(mode="json"),
            LearningObjective(
                objective_id="read-pred-04",
                title="Making Predictions",
                concept="Using clues to predict what might happen next",
                order=4,
                prerequisites=["read-seq-03"],
                assessment_criteria="Child makes logical predictions with supporting evidence",
                difficulty=3,
                estimated_turns=12,
                hints=[
                    "Look for clues in text",
                    "Think about what usually happens",
                    "Explain your thinking"
                ],
                tags=["prediction", "inference"]
            ).model_dump(mode="json"),
            LearningObjective(
                objective_id="read-feel-05",
                title="Understanding Feelings",
                concept="Identifying emotions characters feel and why",
                order=5,
                prerequisites=["read-char-02"],
                assessment_criteria="Child identifies emotions and explains the cause",
                difficulty=2,
                estimated_turns=10,
                hints=[
                    "Name the feeling",
                    "Find what caused it",
                    "Connect to own experiences"
                ],
                tags=["emotions", "empathy", "inference"]
            ).model_dump(mode="json"),
        ],
        "estimated_hours": 3.5,
        "tags": ["english", "reading", "comprehension", "universal"],
        "created_by": "system",
    }

    # Track 3: Basic Hindi Grammar (Class 3)
    track3 = {
        "slug": "class-3-hindi-grammar-cbse",
        "title": "Basic Hindi Grammar (Class 3)",
        "description": "Learn fundamental Hindi grammar concepts: noun, pronoun, adjective, verb, and number.",
        "subject": "hindi",
        "board": "CBSE",
        "grade_level": "Class 3",
        "age_range": [7, 9],
        "objectives": [
            LearningObjective(
                objective_id="hindi-sangya-01",
                title="Sangya (Noun)",
                concept="Understanding संज्ञा — names of person, place, thing, or idea",
                order=1,
                prerequisites=[],
                assessment_criteria="Child can identify and categorize nouns in Hindi sentences",
                difficulty=1,
                estimated_turns=10,
                hints=[
                    "व्यक्ति, स्थान, वस्तु, भाव",
                    "Use familiar examples from child's life",
                    "Practice with simple sentences"
                ],
                tags=["grammar", "noun", "sangya"]
            ).model_dump(mode="json"),
            LearningObjective(
                objective_id="hindi-sarvanam-02",
                title="Sarvanam (Pronoun)",
                concept="Understanding सर्वनाम — words that replace nouns (मैं, तुम, वह, etc.)",
                order=2,
                prerequisites=["hindi-sangya-01"],
                assessment_criteria="Child uses correct pronouns in Hindi sentences",
                difficulty=2,
                estimated_turns=12,
                hints=[
                    "मैं, तुम, आप, यह, वह, हम, वे",
                    "Replace names with pronouns",
                    "Practice singular and plural"
                ],
                tags=["grammar", "pronoun", "sarvanam"]
            ).model_dump(mode="json"),
            LearningObjective(
                objective_id="hindi-visheshan-03",
                title="Visheshan (Adjective)",
                concept="Understanding विशेषण — words that describe nouns",
                order=3,
                prerequisites=["hindi-sangya-01"],
                assessment_criteria="Child identifies and uses adjectives to describe nouns in Hindi",
                difficulty=2,
                estimated_turns=10,
                hints=[
                    "गुण, संख्या, परिमाण बताने वाले शब्द",
                    "बड़ा, छोटा, अच्छा, बुरा, etc.",
                    "Practice with objects around child"
                ],
                tags=["grammar", "adjective", "visheshan"]
            ).model_dump(mode="json"),
            LearningObjective(
                objective_id="hindi-kriya-04",
                title="Kriya (Verb)",
                concept="Understanding क्रिया — action words (doing, happening, being)",
                order=4,
                prerequisites=["hindi-sangya-01"],
                assessment_criteria="Child identifies verbs and uses them correctly in sentences",
                difficulty=2,
                estimated_turns=12,
                hints=[
                    "कार्य बताने वाले शब्द",
                    "खाना, पीना, दौड़ना, सोना, etc.",
                    "Act out verbs"
                ],
                tags=["grammar", "verb", "kriya"]
            ).model_dump(mode="json"),
            LearningObjective(
                objective_id="hindi-vachan-05",
                title="Vachan (Number)",
                concept="Understanding वचन — singular (एकवचन) and plural (बहुवचन)",
                order=5,
                prerequisites=["hindi-sangya-01"],
                assessment_criteria="Child converts singular to plural and vice versa correctly",
                difficulty=2,
                estimated_turns=10,
                hints=[
                    "एकवचन → बहुवचन",
                    "लड़का → लड़के, किताब → किताबें",
                    "Practice with common words"
                ],
                tags=["grammar", "number", "vachan"]
            ).model_dump(mode="json"),
        ],
        "estimated_hours": 3.0,
        "tags": ["hindi", "grammar", "cbse", "class-3"],
        "created_by": "system",
    }

    # Upsert tracks (idempotent seeding)
    for track_data in [track1, track2, track3]:
        existing = await db.learning_tracks.find_one({"slug": track_data["slug"]})
        if existing:
            logger.info(f"Track already exists: {track_data['slug']}, updating...")
            await db.learning_tracks.update_one(
                {"slug": track_data["slug"]},
                {"$set": {**track_data, "updated_at": existing.get("created_at")}},
            )
        else:
            logger.info(f"Creating track: {track_data['slug']}")
            await service.create_track(track_data)

    logger.info("✓ Seeded 3 starter learning tracks")
    await disconnect_mongo()


if __name__ == "__main__":
    asyncio.run(seed_tracks())
