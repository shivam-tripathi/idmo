"""Library of skill-building prompt templates per difficulty level."""
from typing import Dict, List

PROMPT_TEMPLATES: Dict[str, Dict[int, List[str]]] = {
    "causal_reasoning": {
        1: [  # Level 1: Recognition
            "What do you think happens when {scenario}?",
            "Does {event_a} make {event_b} happen, or is it the other way around?",
        ],
        2: [  # Level 2: Production
            "Why do you think {phenomenon} happens?",
            "If {condition} was different, what would change?",
        ],
        3: [  # Level 3: Transfer
            "That reminds me of {new_topic} — do you think the same thing happens there?",
            "Can you think of something ELSE where {principle} works the same way?",
        ],
    },
    "comparison": {
        1: [
            "How is a {thing_a} like a {thing_b}?",
            "What's the biggest difference between {thing_a} and {thing_b}?",
        ],
        2: [
            "If you had to pick one, which {category} is more like {thing_a}? Why?",
            "What makes {thing_a} special compared to {thing_b}?",
        ],
        3: [
            "Imagine a world with only {thing_a} and no {thing_b}. What would be different?",
        ],
    },
    "prediction": {
        1: [
            "What do you think will happen next with {event}?",
            "If we do {action}, what's your best guess for what comes after?",
        ],
        2: [
            "What's a surprise that might happen if {scenario}?",
            "Based on what we know about {evidence}, what's likely to change?",
        ],
        3: [
            "Can you predict how {person} will feel if {action} happens?",
        ],
    },
}
