import unittest
from unittest.mock import Mock, patch

from tanuki_core import runtime_bootstrap as bootstrap


class SmokeTests(unittest.TestCase):
    def run_loop(self, callbacks, result=0):
        app = Mock()
        timers = []

        def dispatch():
            for index in callbacks:
                timers[index]()
            return result

        app.exec.side_effect = dispatch
        with patch.object(bootstrap, "QTimer") as timer:
            timer.singleShot.side_effect = lambda ms, fn: timers.append(fn)
            code = bootstrap._run_smoke_loop(app, 3)
        return code, app

    def test_smoke_requires_both_callbacks(self):
        for callbacks in ([], [0], [1]):
            with self.subTest(callbacks=callbacks):
                self.assertNotEqual(self.run_loop(callbacks)[0], 0)

    def test_timer_exits_event_loop(self):
        code, app = self.run_loop([0, 1])
        self.assertEqual(code, 0)
        app.exit.assert_called_once_with(0)
        self.assertEqual(self.run_loop([0, 1], 2)[0], 2)

    def test_timeout_is_fatal_and_cancelled_on_exception(self):
        with (
            patch.object(bootstrap, "_smoke_test_seconds", return_value=3),
            patch.object(bootstrap, "_run_application", side_effect=RuntimeError),
            patch("faulthandler.dump_traceback_later") as arm,
            patch("faulthandler.cancel_dump_traceback_later") as cancel,
            self.assertRaises(RuntimeError),
        ):
            bootstrap.run_application()
        arm.assert_called_once_with(45, exit=True)
        cancel.assert_called_once_with()
