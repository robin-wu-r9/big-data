"""Check that the skill can be found and the documented paths agree."""
import subprocess
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class SkillTests(unittest.TestCase):
    def test_skill_metadata(self):
        source = ROOT / ".claude/skills/storm/SKILL.md"
        start, header, body = source.read_text(encoding="utf-8").split("---", 2)
        self.assertFalse(start.strip())
        self.assertIn("name: storm", header.splitlines())
        self.assertRegex(header, r"(?m)^description: \S")
        self.assertIn("storm_output", body)
        readme = (ROOT / "README.md").read_text(encoding="utf-8")
        self.assertIn(source.relative_to(ROOT).as_posix(), readme)

    def test_generated_output_is_ignored(self):
        subprocess.run(["git", "check-ignore", "-q", "storm_output/example.md"],
                       cwd=ROOT, check=True)
