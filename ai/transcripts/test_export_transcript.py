import json
import os
import tempfile
import unittest

import export_transcript as ex


def read(path):
    with open(path) as file:
        return file.read()


def record(kind, content, **extra):
    return {"type": kind, "timestamp": "2026-12-10T09:51:40.210Z", "isSidechain": False, "message": {"role": kind, "content": content}, **extra}


class ConvertTests(unittest.TestCase):
    def test_user_prompt_drops_system_blocks(self):
        turns = ex.to_turns([record("user", "<system-reminder>\n전역 지침\n</system-reminder>\n이슈 발행")])

        self.assertEqual(turns, [ex.Turn("사람", "2026-12-10T09:51:40.210Z", "이슈 발행")])

    def test_skips_notifications_hand_backs_meta_summary_sidechain(self):
        turns = ex.to_turns([
            record("user", "<task-notification>\n완료\n</task-notification>"),
            record("user", "Another Claude session sent a message:\n보고"),
            record("user", "확인", isMeta=True),
            record("user", "This session is being continued", isCompactSummary=True),
            record("assistant", [{"type": "text", "text": "서브에이전트 답"}], isSidechain=True),
            record("user", [{"type": "tool_result", "content": "출력"}]),
        ])

        self.assertEqual(turns, [])

    def test_assistant_text_and_tool_summary_without_thinking(self):
        turns = ex.to_turns([
            record("assistant", [{"type": "thinking", "thinking": "속생각"}]),
            record("assistant", [{"type": "text", "text": "결론"}]),
            record("assistant", [{"type": "tool_use", "name": "Bash", "input": {"command": "git status\nls", "description": "Show status"}}]),
            record("assistant", [{"type": "tool_use", "name": "Edit", "input": {"file_path": "/a/b.swift", "old_string": "x"}}]),
            record("assistant", [{"type": "tool_use", "name": "TaskStop", "input": {}}]),
        ])

        self.assertEqual([t.text for t in turns], ["결론", "도구 `Bash`: Show status", "도구 `Edit`: /a/b.swift", "도구 `TaskStop`"])
        self.assertEqual({t.speaker for t in turns}, {"AI"})

    def test_user_list_content_keeps_text_and_marks_images(self):
        turns = ex.to_turns([record("user", [{"type": "text", "text": "이 화면"}, {"type": "image", "source": {}}])])

        self.assertEqual(turns[0].text, "이 화면\n[이미지]")


class MaskTests(unittest.TestCase):
    def test_masks_email_udid_and_local_literals(self):
        text = "a.b@example.com C98EDE23-AD6C-4307-AC24-A877754C69C1 홍길동 TEAM123"

        masked = ex.mask_text(text, {"홍길동": "<user>", "TEAM123": "<team-id>"})

        self.assertEqual(masked, "<email> <udid> <user> <team-id>")

    def test_masks_uuid_inside_identifiers(self):
        masked = ex.mask_text("mcp__34d0593f-b0f7-4cb9-b414-e64f6683b890__render", {})

        self.assertEqual(masked, "mcp__<udid>__render")

    def test_applies_base_mask_for_home_paths_and_tokens(self):
        masked = ex.mask_text(f"{os.environ['HOME']}/x ghp_{'a' * 30}", {})

        self.assertEqual(masked, "~/x ***")


class RenderTests(unittest.TestCase):
    def test_splits_files_under_limit_and_writes_index(self):
        turns = [ex.Turn("사람" if i % 2 == 0 else "AI", f"2026-12-10T10:{i:02d}:00Z", "가" * 300) for i in range(20)]

        with tempfile.TemporaryDirectory() as out:
            ex.write_transcript(turns, out, limit_bytes=3000, mask_table={})
            parts = sorted(f for f in os.listdir(out) if f != "README.md")
            self.assertGreater(len(parts), 1)
            for part in parts:
                self.assertLessEqual(os.path.getsize(os.path.join(out, part)), 3000)
            body = "".join(read(os.path.join(out, p)) for p in parts)
            self.assertEqual(body.count("가" * 300), 20)
            index = read(os.path.join(out, "README.md"))
            for part in parts:
                self.assertIn(f"]({part})", index)

    def test_user_turn_is_quoted_with_kst_heading(self):
        text = ex.render_turn(ex.Turn("사람", "2026-12-10T09:51:40.210Z", "한 줄\n## 제목"))

        self.assertEqual(text, "### 사람 · 2026-12-10 18:51 KST\n\n> 한 줄\n> ## 제목\n\n")


if __name__ == "__main__":
    unittest.main()
