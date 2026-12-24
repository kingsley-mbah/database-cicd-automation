import json
import unittest
import xml.etree.ElementTree as ET
from pathlib import Path
from scripts.verify_schema import parse_jdbc

ROOT = Path(__file__).resolve().parents[1]
NS = {"lb": "http://www.liquibase.org/xml/ns/dbchangelog"}


class RepositoryTests(unittest.TestCase):
    def test_changelog_includes_and_rollbacks(self):
        master = ET.parse(ROOT / "liquibase/db.changelog-master.xml").getroot()
        includes = master.findall("lb:include", NS)
        self.assertEqual(len(includes), 3)
        ids = []
        for child in includes:
            changes = ET.parse(ROOT / "liquibase" / child.attrib["file"]).getroot()
            entries = changes.findall("lb:changeSet", NS)
            self.assertEqual(len(entries), 1)
            self.assertIsNotNone(entries[0].find("lb:rollback/lb:sql", NS))
            ids.append(entries[0].attrib["id"])
        self.assertEqual(len(ids), len(set(ids)))

    def test_cloudformation_guardrails(self):
        template = json.loads((ROOT / "cloudformation/aurora.json").read_text())
        cluster = template["Resources"]["Cluster"]
        self.assertTrue(cluster["Properties"]["StorageEncrypted"])
        self.assertTrue(cluster["Properties"]["ManageMasterUserPassword"])
        self.assertEqual(cluster["DeletionPolicy"], "Snapshot")
        self.assertEqual(template["Parameters"]["ProtectDeletion"]["Default"], "true")
        self.assertFalse(template["Resources"]["Instance"]["Properties"]["PubliclyAccessible"])
        self.assertNotIn("MasterUserPassword", cluster["Properties"])

    def test_terraform_guardrails(self):
        code = (ROOT / "terraform/modules/aurora/main.tf").read_text()
        self.assertRegex(code, r"storage_encrypted\s*=\s*true")
        self.assertRegex(code, r"manage_master_user_password\s*=\s*true")
        self.assertRegex(code, r"publicly_accessible\s*=\s*false")
        self.assertRegex(code, r"skip_final_snapshot\s*=\s*false")

    def test_ci_no_cloud_apply(self):
        workflow = (ROOT / ".github/workflows/checks.yml").read_text()
        self.assertNotIn("terraform apply", workflow)
        self.assertNotIn("execute-change-set", workflow)
        self.assertIn("test_local.sh", workflow)

    def test_jdbc_secure(self):
        result = parse_jdbc("jdbc:postgresql://db.example.test:5432/cicd_lab?sslmode=verify-full")
        self.assertEqual(result["dbname"], "cicd_lab")
        self.assertEqual(result["sslmode"], "verify-full")

    def test_jdbc_reject_credentials_and_downgrade(self):
        for url in ["jdbc:postgresql://user:pass@host/db?sslmode=verify-full",
                    "jdbc:postgresql://host/db?sslmode=require",
                    "jdbc:postgresql://host/db?sslmode=verify-full&sslmode=disable"]:
            with self.subTest(url=url), self.assertRaises(ValueError):
                parse_jdbc(url)


if __name__ == "__main__":
    unittest.main()
