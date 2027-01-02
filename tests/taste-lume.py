"""Exercise the Lume renderer without network access or browser dependencies."""
from pathlib import Path
from runpy import run_path
import unittest

SCRIPT = Path(__file__).resolve().parents[1] / "config/shared/agents/skills/taste-lume/scripts/render.py"
render = run_path(str(SCRIPT))["render"]


class RenderTests(unittest.TestCase):
    def test_insert_and_reapply(self):
        html = '<html><head><style id="product">p{color:red}</style></head><body><p>Text</p></body></html>'
        result = render(html, 'body{margin:0}').decode()
        self.assertIn('<style id="product">p{color:red}</style>', result)
        self.assertIn('<body><p>Text</p></body>', result)
        self.assertEqual(render(result, 'body{margin:0}'), result.encode())

    def test_legacy_end_tag_preserves_following_style(self):
        product = '<style id="product">.product{color:red}</style>'
        for end in ('</STYLE>', '</style >', '</style>'):
            html = '<head><style data-taste="marcos">old' + end + product + '</head><body></body>'
            result = render(html, 'body{margin:0}').decode()
            self.assertIn(product, result)
            self.assertNotIn('data-taste="marcos"', result)
            self.assertEqual(result.count('data-taste="lume"'), 1)

    def test_unclosed_and_multiple_layers_rejected(self):
        layer = '<style data-taste="lume">'
        with self.assertRaisesRegex(ValueError, 'Unclosed'):
            render('<head>' + layer + 'old', '')
        with self.assertRaisesRegex(ValueError, 'Ambiguous'):
            render('<head>' + layer + '</style>' + layer + '</style></head>', '')


if __name__ == "__main__":
    unittest.main()
