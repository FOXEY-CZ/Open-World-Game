import copy
import json
import tempfile
import unittest
from pathlib import Path
from compare_render_profiles import EXPECTED, compare

class CompareProfilesTest(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.base = dict(version='0.6.10', resolution='(960, 540)', renderer='gl_compatibility', adapter='synthetic', adapter_api='4.5', engine='4.3.stable', samples=[dict(mode=m, view=v, quality=q, frames=90, mean_ms=20.0, p50_ms=19.0, p95_ms=25.0, mean_fps=50.0, mean_draw_calls=100.0, mean_primitives=10000.0, mean_objects=50.0) for m,v,q in sorted(EXPECTED)])
        self.candidate = copy.deepcopy(self.base)
        self.candidate['version'] = '0.6.11'
    def run_compare(self):
        a, b = [Path(self.temp.name)/n for n in ('a.json','b.json')]
        a.write_text(json.dumps(self.base), encoding='utf-8')
        b.write_text(json.dumps(self.candidate), encoding='utf-8')
        return compare(a,b)
    def test_valid(self):
        self.candidate['samples'][0]['mean_draw_calls']=110.0
        result=self.run_compare()
        self.assertEqual(len(result['comparisons']),12)
        self.assertEqual(result['comparisons'][0]['metrics']['mean_draw_calls']['change_pct'],10.0)
    def test_missing(self):
        self.candidate['samples'].pop()
        with self.assertRaises(ValueError): self.run_compare()
    def test_duplicate(self):
        self.candidate['samples'].append(self.candidate['samples'][0])
        with self.assertRaises(ValueError): self.run_compare()
    def test_wrong_frame_count(self):
        self.candidate['samples'][0]['frames']=89
        with self.assertRaises(ValueError): self.run_compare()
    def test_invalid_metric(self):
        for invalid in (0,-1,float('nan'),float('inf'),'10'):
            with self.subTest(invalid=invalid):
                self.candidate['samples'][0]['mean_draw_calls']=invalid
                with self.assertRaises(ValueError): self.run_compare()
    def test_percentiles(self):
        self.candidate['samples'][0]['p95_ms']=18
        with self.assertRaises(ValueError): self.run_compare()
    def test_inconsistent_fps(self):
        self.candidate['samples'][0]['mean_fps']=60
        with self.assertRaises(ValueError): self.run_compare()
    def test_metadata(self):
        for field in ('resolution','renderer','adapter','adapter_api','engine'):
            with self.subTest(field=field):
                self.candidate[field]='different'
                with self.assertRaises(ValueError): self.run_compare()
                self.candidate[field]=self.base[field]
    def test_boolean_metric(self):
        self.candidate['samples'][0]['mean_draw_calls']=True
        with self.assertRaises(ValueError): self.run_compare()

if __name__ == '__main__': unittest.main()
