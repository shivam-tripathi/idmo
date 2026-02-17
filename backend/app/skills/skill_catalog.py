"""Canonical catalog of microskills coached by the engine."""
from typing import List, Dict
from pydantic import BaseModel


class SkillDefinition(BaseModel):
    id: str
    name: str
    description: str
    age_range: List[int]
    prompt_types: List[str]
    difficulty_levels: int


SKILL_CATALOG: Dict[str, SkillDefinition] = {
    # Core cognitive skills (existing)
    "skill_001": SkillDefinition(
        id="skill_001",
        name="Causal Reasoning",
        description="Understanding cause and effect relationships",
        age_range=[6, 10],
        prompt_types=["prediction", "explanation", "causal"],
        difficulty_levels=2,
    ),
    "skill_002": SkillDefinition(
        id="skill_002",
        name="Pattern Recognition",
        description="Finding patterns and similarities",
        age_range=[5, 10],
        prompt_types=["pattern", "observation"],
        difficulty_levels=3,
    ),
    "causal_reasoning": SkillDefinition(
        id="causal_reasoning",
        name="Causal Reasoning",
        description="Understanding cause and effect relationships",
        age_range=[6, 10],
        prompt_types=["prediction", "explanation", "causal"],
        difficulty_levels=3,
    ),
    "comparison": SkillDefinition(
        id="comparison",
        name="Comparison",
        description="Finding similarities and differences",
        age_range=[6, 10],
        prompt_types=["comparison"],
        difficulty_levels=3,
    ),
    "prediction": SkillDefinition(
        id="prediction",
        name="Prediction",
        description="Anticipating outcomes from evidence",
        age_range=[6, 10],
        prompt_types=["prediction", "sequence"],
        difficulty_levels=3,
    ),
    "classification": SkillDefinition(
        id="classification",
        name="Classification",
        description="Grouping things by shared properties",
        age_range=[6, 9],
        prompt_types=["comparison", "explanation"],
        difficulty_levels=2,
    ),
    "sequencing": SkillDefinition(
        id="sequencing",
        name="Sequencing",
        description="Ordering events or steps logically",
        age_range=[6, 8],
        prompt_types=["sequence"],
        difficulty_levels=2,
    ),

    # Expanded cognitive skills (Layer 1)
    "pattern_recognition": SkillDefinition(
        id="pattern_recognition",
        name="Pattern Recognition",
        description="Identifying repeating or systematic patterns",
        age_range=[5, 10],
        prompt_types=["pattern", "observation"],
        difficulty_levels=3,
    ),
    "creative_thinking": SkillDefinition(
        id="creative_thinking",
        name="Creative Thinking",
        description="Generating novel ideas and alternative solutions",
        age_range=[6, 12],
        prompt_types=["brainstorm", "imagination"],
        difficulty_levels=3,
    ),
    "logical_deduction": SkillDefinition(
        id="logical_deduction",
        name="Logical Deduction",
        description="Drawing conclusions from given information",
        age_range=[7, 11],
        prompt_types=["reasoning", "inference"],
        difficulty_levels=3,
    ),
    "spatial_reasoning": SkillDefinition(
        id="spatial_reasoning",
        name="Spatial Reasoning",
        description="Understanding spatial relationships and visualization",
        age_range=[6, 10],
        prompt_types=["visualization", "geometry"],
        difficulty_levels=2,
    ),
    "problem_decomposition": SkillDefinition(
        id="problem_decomposition",
        name="Problem Decomposition",
        description="Breaking complex problems into smaller parts",
        age_range=[7, 12],
        prompt_types=["strategy", "planning"],
        difficulty_levels=3,
    ),
    "analogical_thinking": SkillDefinition(
        id="analogical_thinking",
        name="Analogical Thinking",
        description="Drawing parallels between different situations",
        age_range=[7, 11],
        prompt_types=["analogy", "connection"],
        difficulty_levels=3,
    ),
    "hypothesis_formation": SkillDefinition(
        id="hypothesis_formation",
        name="Hypothesis Formation",
        description="Creating testable explanations for observations",
        age_range=[8, 12],
        prompt_types=["scientific", "exploration"],
        difficulty_levels=3,
    ),
    "metacognition": SkillDefinition(
        id="metacognition",
        name="Metacognition",
        description="Thinking about one's own thinking process",
        age_range=[8, 12],
        prompt_types=["reflection", "strategy"],
        difficulty_levels=2,
    ),
    "perspective_taking": SkillDefinition(
        id="perspective_taking",
        name="Perspective Taking",
        description="Understanding different viewpoints and emotions",
        age_range=[6, 11],
        prompt_types=["empathy", "social"],
        difficulty_levels=2,
    ),
    "numerical_reasoning": SkillDefinition(
        id="numerical_reasoning",
        name="Numerical Reasoning",
        description="Understanding quantity, operations, and magnitude",
        age_range=[6, 10],
        prompt_types=["math", "quantity"],
        difficulty_levels=3,
    ),
}
