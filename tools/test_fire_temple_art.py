"""Check the packed native assets rather than only image-generation outputs."""
import json
from pathlib import Path
import sys
import unittest

sys.path.insert(0,str(Path(__file__).resolve().parent/'content_patches'))
import build_fire_temple_art as art
import build_fire_temple_gameplay as story
from PIL import Image


class ArtTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.root=art.fields(art.amf.Parser((art.CANDIDATE/'dat/GameData.dat').read_bytes()).value())

    def resource(self,value):
        d=art.fields(value);name=d['swfName'];path=art.CANDIDATE/f'swf/{name.split("_")[0]}/{name}.swf'
        if not path.exists():path=art.LIVE/f'swf/{name.split("_")[0]}/{name}.swf'
        self.assertTrue(path.exists(),path)
        frames=art.art_from_swf(path.read_bytes())
        self.assertIn(d['className'],frames)
        return frames[d['className']]

    def test_all_actors_have_renderable_frames_and_bounds(self):
        actors=[('Mob',str(mid)) for mid,*_ in art.MOBS]+[('Npc',str(n[0]).zfill(8)) for n in story.NPCS]
        for section,key in actors:
            actor=art.fields(art.unpack(art.fields(self.root[section])[key]))
            for action,node in actor.items():
                if action=='info':continue
                for f in art.fields(node).values():
                    d=art.fields(f);im=self.resource(d['value'])
                    self.assertIsNotNone(im.getchannel('A').getbbox())
                    self.assertGreater(d.get('delay',0),0)
            self.resource(art.fields(art.fields(actor['info'])['portrait'])['value'])

    def test_map_geometry_and_functional_ladders_are_preserved(self):
        baseline=art.fields(art.amf.Parser((art.LIVE/'dat/GameData.dat').read_bytes()).value())
        for mid,source,*_ in art.MAPS:
            old=art.fields(art.unpack(art.fields(baseline['Map1'])[str(source)]))
            new=art.fields(art.unpack(art.fields(self.root['Map1'])[str(mid)]))
            for key in ('foothold','ladderRope','seat','reactor','item'):
                self.assertEqual(art.amf.write(old[key]),art.amf.write(new[key]),(mid,key))
            for layer in '01234567':
                self.assertEqual(art.amf.write(art.fields(old[layer])['tile']),art.amf.write(art.fields(new[layer])['tile']))

    def test_backgrounds_and_props_resolve_native_classes(self):
        for _,_,_,stem,_ in art.MAPS:
            background=art.fields(art.unpack(art.fields(self.root['Back'])[stem]))['back']
            self.resource(art.fields(art.fields(background)['0'])['value'])
        props=art.fields(art.fields(art.unpack(art.fields(self.root['Obj'])['hinotempl']))['decor'])['stone']
        for entry in art.fields(props).values():self.resource(art.fields(art.fields(entry)['0'])['value'])

    def test_platform_silhouettes_and_origins_stay_identical(self):
        old=art.fields(art.unpack(art.fields(self.root['Tile'])['iwagakure']))
        new=art.fields(art.unpack(art.fields(self.root['Tile'])['hinotempl']))
        for group,entries in old.items():
            for index,node in art.fields(entries).items():
                a=art.fields(node);b=art.fields(art.fields(new[group])[index])
                for key in a.keys()-{'value'}:self.assertEqual(art.amf.write(a[key]),art.amf.write(b[key]))
                self.assertEqual(self.resource(a['value']).getchannel('A').tobytes(),
                                 self.resource(b['value']).getchannel('A').tobytes())

    def test_original_model_images_have_real_alpha_and_expected_grid(self):
        for mid,_,_,stem,*_ in art.MOBS:
            self.assertEqual(len(art.cells(stem,6 if mid>=2000000 else 4)),24 if mid>=2000000 else 16)
        for stem in ('asuma','ino','temple-props'):self.assertEqual(len(art.cells(stem)),16)


if __name__=='__main__':unittest.main()
