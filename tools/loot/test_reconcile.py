"""Verify loot resolver semantics without downloading either licensed source dump."""

from collections import defaultdict
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest

from reconcile import Route, World, queue_rewards, reconcile_routes, template_index
from sources import read_tables


def row(item, reference=0, group=0, mask=1):
    return {"Item": item, "Reference": reference, "GroupId": group, "LootMode": mask,
            "QuestRequired": 0, "MinCount": 1, "MaxCount": 1, "Comment": None}


def condition(kind, else_group, v1, negative=0):
    return {"ConditionTypeOrReference": kind, "ElseGroup": else_group, "ConditionTarget": 0,
            "NegativeCondition": negative, "ScriptName": None, "SourceId": 0,
            "ConditionValue1": v1, "ConditionValue2": 0, "ConditionValue3": 0}


def world(core):
    fixture = World.__new__(World)
    fixture.core = core
    fixture.anomalies = set()
    fixture.items = {id: {"FlagsExtra": 0} for id in (50, 51, 52, 53)}
    fixture.conditions = defaultdict(list)
    fixture.condition_templates = defaultdict(list)
    fixture.tables = {
        "creature": {7: [row(100, reference=10, group=1)]},
        "reference": {
            10: [row(50, group=1), row(51, group=2), row(101, reference=11, group=2),
                 row(53, group=1, mask=2)],
            11: [row(52, group=2), row(102, reference=10, group=2)],
        },
    }
    return fixture


class SourceTests(unittest.TestCase):
    def test_mysql_insert_shapes(self):
        text = """CREATE TABLE `items` (
  `id` int,
  `name` varchar(30),
  `category` int
);
INSERT INTO `items` VALUES (1,'one, two (test)',4),(2,'Jack\\'s',5);
INSERT INTO `items` VALUES
(3,'three',6),
(4,NULL,7);
"""
        with TemporaryDirectory() as directory:
            path = Path(directory) / "fixture.sql"
            path.write_text(text, encoding="utf-8")
            records = list(read_tables(path, {"items": ("name", "id")}))
        self.assertEqual(records, [("items", {"id": 1, "name": "one, two (test)"}),
                                   ("items", {"id": 2, "name": "Jack's"}),
                                   ("items", {"id": 3, "name": "three"}),
                                   ("items", {"id": 4, "name": None})])

    def test_grouped_reference_semantics_and_cycles(self):
        ac, tc = world("ac"), world("tc")
        self.assertEqual({path[-1].item for path in ac.flatten("creature", 7)}, {50, 51, 52, 53})
        self.assertEqual({path[-1].item for path in tc.flatten("creature", 7)}, {50, 53})
        self.assertIn(("reference_cycle", "reference", 10, 0), ac.anomalies)
        self.assertFalse(tc.anomalies)

    def test_masks_and_alternative_conditions(self):
        fixture = world("tc")
        fixture.conditions[10, 10, 53] = [condition(6, 0, 469), condition(-123, 1, 0)]
        fixture.condition_templates[123] = [condition(8, 0, 5384, negative=1)]
        route = Route("creature", 5, 6, 7, "", {1: "Default"})
        raw, supported, _, routes = reconcile_routes(fixture, [route], True)
        self.assertEqual(raw, {50, 53})
        self.assertEqual(supported, {50})
        path = next(row for row in routes[0]["paths"] if row["item_id"] == 53)
        self.assertFalse(path["contexts"])
        self.assertEqual(path["conditions"][0]["path_index"], 1)
        rules = path["conditions"][0]["rules"]
        self.assertEqual([rule["else_group"] for rule in rules], [0, 1])
        self.assertTrue(rules[1]["reference_conditions"][0]["negative"])
        hard_route = route._replace(masks={1: "Default", 3: "Hard"})
        self.assertEqual(reconcile_routes(fixture, [hard_route])[1], {50, 53})

    def test_historical_and_wrath_raid_difficulty_indices(self):
        self.assertEqual(template_index({"kind": "raid", "expansion": "tbc"}, "n25"), 0)
        self.assertEqual(template_index({"kind": "raid", "expansion": "wotlk"}, "n25"), 1)
        self.assertEqual(template_index({"kind": "raid", "expansion": "wotlk"}, "h25"), 3)
        self.assertEqual(template_index({"kind": "dungeon", "expansion": "tbc"}, "h5"), 1)

    def test_event_reward_and_container_are_separate_sources(self):
        fixture = world("ac")
        fixture.queues = {1: [{"firstQuestId": 2}]}
        fixture.tables["quest"] = {2: [row(50)]}
        fixture.tables["item"] = {50: [row(51)]}
        direct, contents = list(queue_rewards(fixture, 1))
        self.assertEqual((direct.table, direct.actor_id, direct.loot_id), ("quest", 1, 2))
        self.assertEqual((contents.table, contents.actor_id, contents.loot_id), ("item", 50, 50))
        self.assertEqual(reconcile_routes(fixture, [direct, contents])[0], {50, 51})


if __name__ == "__main__":
    unittest.main()
