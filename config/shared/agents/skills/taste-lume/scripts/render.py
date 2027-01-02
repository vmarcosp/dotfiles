"""Embed the offline Lume palette, typography, notices and an editorial CSS layer."""
import argparse
import base64
import re
from html.parser import HTMLParser
from pathlib import Path

ASSETS = Path(__file__).resolve().parents[1] / 'assets'
START = '<style data-taste="lume">'
LEGACY_START = '<style data-taste="marcos">'
END = '</style>'


class InsertionPoint(HTMLParser):
    """Locate actual tags without reserializing the author's HTML or matching script text."""

    def __init__(self, html):
        super().__init__()
        self.html = html
        self.lines = [0] + [m.end() for m in re.finditer('\n', html)]
        self.pos = self.layer = self.layer_end = None
        self.feed(html)
        self.close()
        if self.layer is not None and self.layer_end is None:
            raise ValueError('Unclosed Lume layer')

    def source_index(self):
        line, col = self.getpos()
        return self.lines[line - 1] + col

    def handle_starttag(self, tag, attrs):
        if tag == 'body' and self.pos is None:
            self.pos = self.source_index()
        if tag == 'style' and any(('data-taste', name) in attrs for name in ('lume', 'marcos')):
            if self.layer is not None or self.get_starttag_text() not in (START, LEGACY_START):
                raise ValueError('Ambiguous Lume layer')
            self.layer = self.source_index()

    def handle_endtag(self, tag):
        if tag == 'style' and self.layer is not None and self.layer_end is None:
            self.layer_end = self.html.index('>', self.source_index()) + 1
        if tag == 'head' and self.pos is None:
            self.pos = self.source_index()


def render(html, rules):
    css = (ASSETS / 'tokens.css').read_text(encoding='utf-8')
    for name, mime in [('instrument-regular.woff2', 'font/woff2'),
                       ('instrument-italic.woff2', 'font/woff2'),
                       ('dm-sans.woff2', 'font/woff2'), ('grain.png', 'image/png'),
                       ('mark.svg', 'image/svg+xml')]:
        data = base64.b64encode((ASSETS / name).read_bytes()).decode('ascii')
        css = css.replace(f'url({name})', f'url("data:{mime};base64,{data}")')
    notices = '\n'.join((ASSETS / name).read_text(encoding='utf-8') for name in
                        ('DM-Sans-LICENSE.txt', 'Instrument-Serif-LICENSE.txt'))
    if re.search(r'</style', rules, re.I):
        raise ValueError('Expected CSS only')
    layer = START + '/*\n' + notices + '\n*/\n' + css + '\n' + rules + END
    point = InsertionPoint(html)
    if point.layer is not None:
        i = point.layer
        j = point.layer_end
    elif point.pos is not None:
        i = j = point.pos
    else:
        raise ValueError('Expected an explicit head end or body start')
    data = (html[:i] + layer + html[j:]).encode('utf-8')
    if len(data) > 5 * 1024 * 1024:
        raise ValueError('Over 5 MiB')
    return data


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    for field in ('source', 'css', 'output'):
        parser.add_argument(field, type=Path)
    args = parser.parse_args()
    if args.output.resolve() in (args.source.resolve(), args.css.resolve()):
        parser.error('Write to a separate output file')
    args.output.write_bytes(render(args.source.read_bytes().decode('utf-8'),
                                   args.css.read_text(encoding='utf-8')))
