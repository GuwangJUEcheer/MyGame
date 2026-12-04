"""The 八门 panel's totals are 32-bit on the wire (the client's SubAttribute.decode reads an int), so a big total shows in full."""
import struct
import unittest
from unittest.mock import Mock

import fake_flash_server as game
import test_monster_rewards as rewards


class MaiWireTests(unittest.TestCase):
    def sent_attribute_values(self, value):
        session = rewards.session(1)
        session.send_original_packet = Mock()
        fields = [str(int(game.ServerOpcode.MAI)), "3", "1", "-", f"7&{value}", "0", "0", "0", "0"]
        self.assertTrue(session._send_original_mai_text(fields))
        body = session.send_original_packet.call_args[0][1]
        offset = 1 + 6 + 8 + 2                                   # action, three shorts, the double, the attribute count
        return struct.unpack_from("<Bi", body, offset)

    def test_an_ordinary_total_is_sent_as_it_is(self):
        self.assertEqual(self.sent_attribute_values(1234), (7, 1234))

    def test_a_total_above_sixteen_bits_is_sent_in_full(self):
        self.assertEqual(self.sent_attribute_values(374_669), (7, 374_669))


if __name__ == "__main__":
    unittest.main()
