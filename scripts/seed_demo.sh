#!/usr/bin/env bash
# =============================================================================
# seed_demo.sh — Populate task-gtd with realistic GTD demo data
#
# Usage:
#   ./scripts/seed_demo.sh          # Wipe & seed
#   ./scripts/seed_demo.sh --keep   # Seed without wiping (additive)
#
# Database: ~/.local/share/com.taskgtd.task_gtd/databases/tasks.db
# IMPORTANT: Close the app before running this script.
# =============================================================================
set -euo pipefail

DB_PATH="$HOME/.local/share/com.taskgtd.task_gtd/databases/tasks.db"
BACKUP_PATH="${DB_PATH}.backup.$(date +%Y%m%d_%H%M%S)"

if [ ! -f "$DB_PATH" ]; then
	echo "ERROR: Database not found at $DB_PATH"
	echo "Run the app at least once to create the database, then close it."
	exit 1
fi

if pgrep -f "task_gtd" >/dev/null 2>&1; then
	echo "WARNING: The app appears to be running. Close it first."
	read -rp "Continue anyway? [y/N] " confirm
	[[ "$confirm" =~ ^[Yy]$ ]] || exit 0
fi

cp "$DB_PATH" "$BACKUP_PATH"
echo "Backed up to: $BACKUP_PATH"

if [[ "${1:-}" != "--keep" ]]; then
	echo "Wiping existing data..."
	sqlite3 "$DB_PATH" <<'WIPE'
DELETE FROM task_tags;
DELETE FROM subtasks;
DELETE FROM tasks;
DELETE FROM projects;
DELETE FROM areas;
DELETE FROM contexts;
DELETE FROM tags;
DELETE FROM review_sessions;
WIPE
	echo "Data wiped."
fi

# ─── Timestamps (Unix epoch seconds) ────────────────────────────
NOW=$(date +%s)
HLC=$(date -u +%Y-%m-%dT%H:%M:%S.000000)
NODE_ID="seed-node"

# Relative timestamps
TODAY_START=$(date -d "today 00:00" +%s)
TOMORROW=$(date -d "+1 day 09:00" +%s)
IN_2_DAYS=$(date -d "+2 days 09:00" +%s)
IN_3_DAYS=$(date -d "+3 days 09:00" +%s)
IN_4_DAYS=$(date -d "+4 days 09:00" +%s)
IN_5_DAYS=$(date -d "+5 days 09:00" +%s)
IN_7_DAYS=$(date -d "+7 days 09:00" +%s)
IN_10_DAYS=$(date -d "+10 days 09:00" +%s)
IN_14_DAYS=$(date -d "+14 days 09:00" +%s)
IN_21_DAYS=$(date -d "+21 days 09:00" +%s)
IN_30_DAYS=$(date -d "+30 days 09:00" +%s)
YESTERDAY=$(date -d "-1 day 09:00" +%s)
AGO_2_DAYS=$(date -d "-2 days 09:00" +%s)
AGO_3_DAYS=$(date -d "-3 days 09:00" +%s)
AGO_5_DAYS=$(date -d "-5 days 09:00" +%s)
AGO_7_DAYS=$(date -d "-7 days 09:00" +%s)
AGO_10_DAYS=$(date -d "-10 days 09:00" +%s)
AGO_14_DAYS=$(date -d "-14 days 09:00" +%s)
AGO_21_DAYS=$(date -d "-21 days 09:00" +%s)
AGO_30_DAYS=$(date -d "-30 days 09:00" +%s)
AGO_45_DAYS=$(date -d "-45 days 09:00" +%s)
AGO_60_DAYS=$(date -d "-60 days 09:00" +%s)

echo "Seeding demo data..."

sqlite3 "$DB_PATH" <<SQL

-- ═══════════════════════════════════════════════════════════════════
-- AREAS (3)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO areas (id, name, sort_order, created_at, is_deleted, hlc, node_id, modified) VALUES
  ('a0000000-0001-7000-8000-000000000001', 'Work',             0, ${AGO_60_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('a0000000-0001-7000-8000-000000000002', 'Personal',         1, ${AGO_60_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('a0000000-0001-7000-8000-000000000003', 'Health & Fitness', 2, ${AGO_60_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}');

-- ═══════════════════════════════════════════════════════════════════
-- CONTEXTS (6)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO contexts (id, name, icon, sort_order, created_at, is_deleted, hlc, node_id, modified) VALUES
  ('c0000000-0001-7000-8000-000000000001', '@Computer',  NULL, 0, ${AGO_60_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('c0000000-0001-7000-8000-000000000002', '@Home',      NULL, 1, ${AGO_60_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('c0000000-0001-7000-8000-000000000003', '@Errands',   NULL, 2, ${AGO_60_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('c0000000-0001-7000-8000-000000000004', '@Phone',     NULL, 3, ${AGO_60_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('c0000000-0001-7000-8000-000000000005', '@Office',    NULL, 4, ${AGO_60_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('c0000000-0001-7000-8000-000000000006', '@Anywhere',  NULL, 5, ${AGO_60_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}');

-- ═══════════════════════════════════════════════════════════════════
-- TAGS (8)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO tags (id, name, color, sort_order, created_at, is_deleted, hlc, node_id, modified) VALUES
  ('d0000000-0001-7000-8000-000000000001', 'Urgent',    '#D4816B', 0, ${AGO_60_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('d0000000-0001-7000-8000-000000000002', 'Quick Win', '#E8A87C', 1, ${AGO_60_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('d0000000-0001-7000-8000-000000000003', 'Deep Work', '#6B8FD4', 2, ${AGO_60_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('d0000000-0001-7000-8000-000000000004', 'Blocked',   '#9B9B9B', 3, ${AGO_60_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('d0000000-0001-7000-8000-000000000005', 'Creative',  '#D4916B', 4, ${AGO_60_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('d0000000-0001-7000-8000-000000000006', 'Admin',     '#C4956A', 5, ${AGO_60_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('d0000000-0001-7000-8000-000000000007', 'Meeting',   '#85B09A', 6, ${AGO_60_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('d0000000-0001-7000-8000-000000000008', 'Learning',  '#7FAFCA', 7, ${AGO_60_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}');

-- ═══════════════════════════════════════════════════════════════════
-- PROJECTS (10)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO projects (id, name, notes, area_id, pinned_next_action_id, sort_order, created_at, is_deleted, hlc, node_id, modified) VALUES
  ('b0000000-0001-7000-8000-000000000001', 'Redesign Company Website',    'Full redesign with new brand guidelines. Target launch: end of Q2.', 'a0000000-0001-7000-8000-000000000001', NULL, 0, ${AGO_45_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('b0000000-0001-7000-8000-000000000002', 'New Hire Onboarding Program', 'Create a 30/60/90 day onboarding plan for engineering hires.',        'a0000000-0001-7000-8000-000000000001', NULL, 1, ${AGO_30_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('b0000000-0001-7000-8000-000000000003', 'Kitchen Renovation',          'Replace countertops, backsplash, and lighting. Budget: 12k.',        'a0000000-0001-7000-8000-000000000002', NULL, 2, ${AGO_30_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('b0000000-0001-7000-8000-000000000004', 'Train for Half Marathon',     '16-week training plan. Race date: May 15.',                          'a0000000-0001-7000-8000-000000000003', NULL, 3, ${AGO_45_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('b0000000-0001-7000-8000-000000000005', 'File 2025 Taxes',             'Gather docs, review deductions, file by April 15.',                  'a0000000-0001-7000-8000-000000000002', NULL, 4, ${AGO_21_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('b0000000-0001-7000-8000-000000000006', 'Launch Personal Blog',        'Set up hosting, write 3 initial posts, design logo.',                'a0000000-0001-7000-8000-000000000002', NULL, 5, ${AGO_14_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('b0000000-0001-7000-8000-000000000007', 'Spring Garden Setup',         'Plan beds, order seeds, build raised beds.',                         'a0000000-0001-7000-8000-000000000002', NULL, 6, ${AGO_30_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('b0000000-0001-7000-8000-000000000008', 'Q1 Performance Review',       'Analyze crash rates, slow screens, and user retention metrics.',      'a0000000-0001-7000-8000-000000000001', NULL, 7, ${AGO_14_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('b0000000-0001-7000-8000-000000000009', 'Move to New Apartment',       'Lease signed. Move-in date April 1. Pack, transfer utilities, etc.', 'a0000000-0001-7000-8000-000000000002', NULL, 8, ${AGO_7_DAYS},  0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('b0000000-0001-7000-8000-000000000010', 'Learn Rust',                  'Work through The Rust Book, build a CLI tool as practice project.',  'a0000000-0001-7000-8000-000000000001', NULL, 9, ${AGO_21_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}');


-- ═══════════════════════════════════════════════════════════════════
-- TASKS
-- ═══════════════════════════════════════════════════════════════════

-- ─── INBOX (8 fresh captures) ───────────────────────────────────
INSERT INTO tasks (id, title, notes, notes_format, due_date, defer_date, sort_order, is_completed, completed_at, created_at, project_id, context_id, status, waiting_for_person, waiting_for_date, recurrence_rule, recurrence_type, eisenhower_quadrant, is_deleted, hlc, node_id, modified) VALUES
  ('t0000000-0001-7000-8000-000000000001', 'Look into that project management tool Sarah mentioned',  '', 'markdown', NULL, NULL, 0, 0, NULL, ${NOW}, NULL, NULL, 'inbox', NULL, NULL, NULL, NULL, 'q2', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0001-7000-8000-000000000002', 'Book dentist appointment for cleaning',                   '', 'markdown', NULL, NULL, 1, 0, NULL, ${NOW}, NULL, NULL, 'inbox', NULL, NULL, NULL, NULL, 'q2', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0001-7000-8000-000000000003', 'Read article on Rust async patterns',                     'https://blog.example.com/rust-async-deep-dive', 'markdown', NULL, NULL, 2, 0, NULL, ${NOW}, NULL, NULL, 'inbox', NULL, NULL, NULL, NULL, 'q2', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0001-7000-8000-000000000004', 'Idea: automate weekly standup notes with AI summary',     '', 'markdown', NULL, NULL, 3, 0, NULL, ${NOW}, NULL, NULL, 'inbox', NULL, NULL, NULL, NULL, 'q2', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0001-7000-8000-000000000005', 'Return library books — overdue!',                         '', 'markdown', NULL, NULL, 4, 0, NULL, ${NOW}, NULL, NULL, 'inbox', NULL, NULL, NULL, NULL, 'q2', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0001-7000-8000-000000000006', 'Buy birthday gift for Mom',                               'She mentioned wanting a new cookbook — Italian maybe?', 'markdown', NULL, NULL, 5, 0, NULL, ${NOW}, NULL, NULL, 'inbox', NULL, NULL, NULL, NULL, 'q2', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0001-7000-8000-000000000007', 'Check if car registration renewal is due',                '', 'markdown', NULL, NULL, 6, 0, NULL, ${NOW}, NULL, NULL, 'inbox', NULL, NULL, NULL, NULL, 'q2', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0001-7000-8000-000000000008', 'Research standing desk converters',                       'Budget under 400. Flexispot vs Uplift vs Jarvis.', 'markdown', NULL, NULL, 7, 0, NULL, ${NOW}, NULL, NULL, 'inbox', NULL, NULL, NULL, NULL, 'q2', 0, '${HLC}', '${NODE_ID}', '${HLC}');


-- ─── NEXT ACTIONS — Website Redesign (4 tasks) ─────────────────
INSERT INTO tasks (id, title, notes, notes_format, due_date, defer_date, sort_order, is_completed, completed_at, created_at, project_id, context_id, status, waiting_for_person, waiting_for_date, recurrence_rule, recurrence_type, eisenhower_quadrant, is_deleted, hlc, node_id, modified) VALUES
  ('t0000000-0002-7000-8000-000000000001', 'Review wireframes from design team',              'Check Figma link in #design channel. Focus on mobile nav.', 'markdown', ${TOMORROW}, NULL, 0, 0, NULL, ${AGO_5_DAYS}, 'b0000000-0001-7000-8000-000000000001', 'c0000000-0001-7000-8000-000000000001', 'next_action', NULL, NULL, NULL, NULL, 'q1', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0002-7000-8000-000000000002', 'Set up staging environment for new site',         'Need Docker config + CI pipeline', 'markdown', ${IN_3_DAYS}, NULL, 1, 0, NULL, ${AGO_5_DAYS}, 'b0000000-0001-7000-8000-000000000001', 'c0000000-0001-7000-8000-000000000001', 'next_action', NULL, NULL, NULL, NULL, 'q2', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0002-7000-8000-000000000003', 'Write copy for the About page',                   'Keep it conversational, about 300 words. Mention founding story.', 'markdown', ${IN_7_DAYS}, NULL, 2, 0, NULL, ${AGO_10_DAYS}, 'b0000000-0001-7000-8000-000000000001', 'c0000000-0001-7000-8000-000000000001', 'next_action', NULL, NULL, NULL, NULL, 'q2', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0002-7000-8000-000000000004', 'Migrate blog posts to new CMS',                   'Export from WordPress, import to Sanity. Check image refs.', 'markdown', ${IN_14_DAYS}, NULL, 3, 0, NULL, ${AGO_10_DAYS}, 'b0000000-0001-7000-8000-000000000001', 'c0000000-0001-7000-8000-000000000001', 'next_action', NULL, NULL, NULL, NULL, 'q3', 0, '${HLC}', '${NODE_ID}', '${HLC}');

-- ─── NEXT ACTIONS — Onboarding (3 tasks) ────────────────────────
INSERT INTO tasks (id, title, notes, notes_format, due_date, defer_date, sort_order, is_completed, completed_at, created_at, project_id, context_id, status, waiting_for_person, waiting_for_date, recurrence_rule, recurrence_type, eisenhower_quadrant, is_deleted, hlc, node_id, modified) VALUES
  ('t0000000-0003-7000-8000-000000000001', 'Draft 30-day onboarding checklist',               'Include dev environment setup, team intros, first PR expectations', 'markdown', ${IN_5_DAYS}, NULL, 0, 0, NULL, ${AGO_5_DAYS}, 'b0000000-0001-7000-8000-000000000002', 'c0000000-0001-7000-8000-000000000001', 'next_action', NULL, NULL, NULL, NULL, 'q2', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0003-7000-8000-000000000002', 'Schedule meeting with HR about buddy system',     '', 'markdown', ${IN_3_DAYS}, NULL, 1, 0, NULL, ${AGO_3_DAYS}, 'b0000000-0001-7000-8000-000000000002', 'c0000000-0001-7000-8000-000000000004', 'next_action', NULL, NULL, NULL, NULL, 'q2', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0003-7000-8000-000000000003', 'Create template repo with linting and CI setup',  'Base off current best practices doc', 'markdown', ${IN_10_DAYS}, NULL, 2, 0, NULL, ${AGO_3_DAYS}, 'b0000000-0001-7000-8000-000000000002', 'c0000000-0001-7000-8000-000000000001', 'next_action', NULL, NULL, NULL, NULL, 'q2', 0, '${HLC}', '${NODE_ID}', '${HLC}');

-- ─── NEXT ACTIONS — Kitchen Renovation (3 tasks) ────────────────
INSERT INTO tasks (id, title, notes, notes_format, due_date, defer_date, sort_order, is_completed, completed_at, created_at, project_id, context_id, status, waiting_for_person, waiting_for_date, recurrence_rule, recurrence_type, eisenhower_quadrant, is_deleted, hlc, node_id, modified) VALUES
  ('t0000000-0004-7000-8000-000000000001', 'Get quotes from 3 contractors',                   'Ask neighbors for referrals. Check Angi and Thumbtack too.', 'markdown', ${IN_7_DAYS}, NULL, 0, 0, NULL, ${AGO_10_DAYS}, 'b0000000-0001-7000-8000-000000000003', 'c0000000-0001-7000-8000-000000000004', 'next_action', NULL, NULL, NULL, NULL, 'q2', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0004-7000-8000-000000000002', 'Pick countertop material samples at Home Depot',  'Quartz vs granite vs butcher block comparison', 'markdown', ${IN_10_DAYS}, NULL, 1, 0, NULL, ${AGO_7_DAYS}, 'b0000000-0001-7000-8000-000000000003', 'c0000000-0001-7000-8000-000000000003', 'next_action', NULL, NULL, NULL, NULL, 'q3', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0004-7000-8000-000000000003', 'Measure kitchen dimensions for layout planning',  'Need exact measurements for contractor quotes', 'markdown', ${IN_5_DAYS}, NULL, 2, 0, NULL, ${AGO_7_DAYS}, 'b0000000-0001-7000-8000-000000000003', 'c0000000-0001-7000-8000-000000000002', 'next_action', NULL, NULL, NULL, NULL, 'q2', 0, '${HLC}', '${NODE_ID}', '${HLC}');

-- ─── NEXT ACTIONS — Half Marathon (3 tasks, recurring) ──────────
INSERT INTO tasks (id, title, notes, notes_format, due_date, defer_date, sort_order, is_completed, completed_at, created_at, project_id, context_id, status, waiting_for_person, waiting_for_date, recurrence_rule, recurrence_type, eisenhower_quadrant, is_deleted, hlc, node_id, modified) VALUES
  ('t0000000-0005-7000-8000-000000000001', 'Run 5 miles — tempo run',                        'Target pace: 8:30/mile. Route: river trail loop.', 'markdown', ${TODAY_START}, NULL, 0, 0, NULL, ${AGO_5_DAYS}, 'b0000000-0001-7000-8000-000000000004', 'c0000000-0001-7000-8000-000000000006', 'next_action', NULL, NULL, 'FREQ=WEEKLY;BYDAY=TU,TH,SA', 'fixed', 'q2', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0005-7000-8000-000000000002', 'Buy new running shoes',                           'Current pair has 400+ miles. Look at Brooks Ghost 16 or Hoka Clifton.', 'markdown', ${IN_3_DAYS}, NULL, 1, 0, NULL, ${AGO_3_DAYS}, 'b0000000-0001-7000-8000-000000000004', 'c0000000-0001-7000-8000-000000000003', 'next_action', NULL, NULL, NULL, NULL, 'q2', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0005-7000-8000-000000000003', 'Register for the Spring Classic Half Marathon',   'Early bird pricing ends next week', 'markdown', ${IN_5_DAYS}, NULL, 2, 0, NULL, ${AGO_3_DAYS}, 'b0000000-0001-7000-8000-000000000004', 'c0000000-0001-7000-8000-000000000001', 'next_action', NULL, NULL, NULL, NULL, 'q2', 0, '${HLC}', '${NODE_ID}', '${HLC}');

-- ─── NEXT ACTIONS — File Taxes (3 tasks, some urgent) ───────────
INSERT INTO tasks (id, title, notes, notes_format, due_date, defer_date, sort_order, is_completed, completed_at, created_at, project_id, context_id, status, waiting_for_person, waiting_for_date, recurrence_rule, recurrence_type, eisenhower_quadrant, is_deleted, hlc, node_id, modified) VALUES
  ('t0000000-0006-7000-8000-000000000001', 'Gather W-2 and 1099 forms',                      '', 'markdown', ${IN_4_DAYS}, NULL, 0, 0, NULL, ${AGO_14_DAYS}, 'b0000000-0001-7000-8000-000000000005', 'c0000000-0001-7000-8000-000000000002', 'next_action', NULL, NULL, NULL, NULL, 'q1', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0006-7000-8000-000000000002', 'Review charitable donation receipts',             'Check email for digital receipts. Also Goodwill drop-off log.', 'markdown', ${IN_7_DAYS}, NULL, 1, 0, NULL, ${AGO_14_DAYS}, 'b0000000-0001-7000-8000-000000000005', 'c0000000-0001-7000-8000-000000000002', 'next_action', NULL, NULL, NULL, NULL, 'q2', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0006-7000-8000-000000000003', 'Schedule appointment with accountant',            'Use same CPA as last year — check calendar availability', 'markdown', ${IN_5_DAYS}, NULL, 2, 0, NULL, ${AGO_7_DAYS}, 'b0000000-0001-7000-8000-000000000005', 'c0000000-0001-7000-8000-000000000004', 'next_action', NULL, NULL, NULL, NULL, 'q1', 0, '${HLC}', '${NODE_ID}', '${HLC}');

-- ─── NEXT ACTIONS — Personal Blog (2 tasks) ────────────────────
INSERT INTO tasks (id, title, notes, notes_format, due_date, defer_date, sort_order, is_completed, completed_at, created_at, project_id, context_id, status, waiting_for_person, waiting_for_date, recurrence_rule, recurrence_type, eisenhower_quadrant, is_deleted, hlc, node_id, modified) VALUES
  ('t0000000-0007-7000-8000-000000000001', 'Choose static site generator (Hugo vs Astro)',    'Leaning Astro for component islands. Test build speed.', 'markdown', ${IN_5_DAYS}, NULL, 0, 0, NULL, ${AGO_7_DAYS}, 'b0000000-0001-7000-8000-000000000006', 'c0000000-0001-7000-8000-000000000001', 'next_action', NULL, NULL, NULL, NULL, 'q3', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0007-7000-8000-000000000002', 'Write first blog post draft: Why I Switched to GTD', 'Outline: old system pain points, GTD discovery, 3-month results', 'markdown', ${IN_14_DAYS}, NULL, 1, 0, NULL, ${AGO_7_DAYS}, 'b0000000-0001-7000-8000-000000000006', 'c0000000-0001-7000-8000-000000000001', 'next_action', NULL, NULL, NULL, NULL, 'q3', 0, '${HLC}', '${NODE_ID}', '${HLC}');

-- ─── NEXT ACTIONS — Q1 Performance Review (3 tasks) ─────────────
INSERT INTO tasks (id, title, notes, notes_format, due_date, defer_date, sort_order, is_completed, completed_at, created_at, project_id, context_id, status, waiting_for_person, waiting_for_date, recurrence_rule, recurrence_type, eisenhower_quadrant, is_deleted, hlc, node_id, modified) VALUES
  ('t0000000-0008-7000-8000-000000000001', 'Pull crash analytics from Sentry dashboard',     'Filter for last 90 days. Export CSV for slides.', 'markdown', ${TOMORROW}, NULL, 0, 0, NULL, ${AGO_3_DAYS}, 'b0000000-0001-7000-8000-000000000008', 'c0000000-0001-7000-8000-000000000001', 'next_action', NULL, NULL, NULL, NULL, 'q1', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0008-7000-8000-000000000002', 'Compare retention metrics Q4 vs Q1',              '', 'markdown', ${IN_3_DAYS}, NULL, 1, 0, NULL, ${AGO_3_DAYS}, 'b0000000-0001-7000-8000-000000000008', 'c0000000-0001-7000-8000-000000000001', 'next_action', NULL, NULL, NULL, NULL, 'q2', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0008-7000-8000-000000000003', 'Draft performance review presentation',          'Template in shared drive. Include team wins and growth areas.', 'markdown', ${IN_7_DAYS}, NULL, 2, 0, NULL, ${AGO_3_DAYS}, 'b0000000-0001-7000-8000-000000000008', 'c0000000-0001-7000-8000-000000000001', 'next_action', NULL, NULL, NULL, NULL, 'q2', 0, '${HLC}', '${NODE_ID}', '${HLC}');

-- ─── NEXT ACTIONS — Move to New Apartment (4 tasks) ─────────────
INSERT INTO tasks (id, title, notes, notes_format, due_date, defer_date, sort_order, is_completed, completed_at, created_at, project_id, context_id, status, waiting_for_person, waiting_for_date, recurrence_rule, recurrence_type, eisenhower_quadrant, is_deleted, hlc, node_id, modified) VALUES
  ('t0000000-0009-7000-8000-000000000001', 'Get moving boxes from U-Haul',                   'Need about 30 medium, 10 large, 5 wardrobe boxes', 'markdown', ${IN_3_DAYS}, NULL, 0, 0, NULL, ${AGO_3_DAYS}, 'b0000000-0001-7000-8000-000000000009', 'c0000000-0001-7000-8000-000000000003', 'next_action', NULL, NULL, NULL, NULL, 'q1', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0009-7000-8000-000000000002', 'Call utility companies for transfer dates',       'Electric, gas, internet, water. Schedule for April 1 switchover.', 'markdown', ${IN_5_DAYS}, NULL, 1, 0, NULL, ${AGO_3_DAYS}, 'b0000000-0001-7000-8000-000000000009', 'c0000000-0001-7000-8000-000000000004', 'next_action', NULL, NULL, NULL, NULL, 'q1', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0009-7000-8000-000000000003', 'Submit change of address with USPS',              'Also update bank, insurance, subscriptions', 'markdown', ${IN_7_DAYS}, NULL, 2, 0, NULL, ${AGO_3_DAYS}, 'b0000000-0001-7000-8000-000000000009', 'c0000000-0001-7000-8000-000000000001', 'next_action', NULL, NULL, NULL, NULL, 'q2', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0009-7000-8000-000000000004', 'Pack books and winter clothes first',             'Start with stuff we wont need for 3 weeks', 'markdown', ${IN_5_DAYS}, NULL, 3, 0, NULL, ${AGO_3_DAYS}, 'b0000000-0001-7000-8000-000000000009', 'c0000000-0001-7000-8000-000000000002', 'next_action', NULL, NULL, NULL, NULL, 'q2', 0, '${HLC}', '${NODE_ID}', '${HLC}');

-- ─── NEXT ACTIONS — Learn Rust (2 tasks) ────────────────────────
INSERT INTO tasks (id, title, notes, notes_format, due_date, defer_date, sort_order, is_completed, completed_at, created_at, project_id, context_id, status, waiting_for_person, waiting_for_date, recurrence_rule, recurrence_type, eisenhower_quadrant, is_deleted, hlc, node_id, modified) VALUES
  ('t0000000-0010-7000-8000-000000000001', 'Complete Rust Book chapters 4-6 (ownership)',     'Key concepts: borrowing, slices, structs', 'markdown', ${IN_7_DAYS}, NULL, 0, 0, NULL, ${AGO_7_DAYS}, 'b0000000-0001-7000-8000-000000000010', 'c0000000-0001-7000-8000-000000000001', 'next_action', NULL, NULL, NULL, NULL, 'q2', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0010-7000-8000-000000000002', 'Build a simple CLI file renamer in Rust',         'Practice: clap for args, walkdir for traversal', 'markdown', ${IN_14_DAYS}, NULL, 1, 0, NULL, ${AGO_7_DAYS}, 'b0000000-0001-7000-8000-000000000010', 'c0000000-0001-7000-8000-000000000001', 'next_action', NULL, NULL, NULL, NULL, 'q3', 0, '${HLC}', '${NODE_ID}', '${HLC}');

-- ─── NEXT ACTIONS — Standalone (no project, 10 tasks) ───────────
INSERT INTO tasks (id, title, notes, notes_format, due_date, defer_date, sort_order, is_completed, completed_at, created_at, project_id, context_id, status, waiting_for_person, waiting_for_date, recurrence_rule, recurrence_type, eisenhower_quadrant, is_deleted, hlc, node_id, modified) VALUES
  ('t0000000-0011-7000-8000-000000000001', 'Review and approve team PTO requests',            '', 'markdown', ${TODAY_START}, NULL, 0, 0, NULL, ${AGO_3_DAYS}, NULL, 'c0000000-0001-7000-8000-000000000001', 'next_action', NULL, NULL, NULL, NULL, 'q1', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0011-7000-8000-000000000002', 'Update password manager — rotate old passwords',  'Several passwords are 6+ months old', 'markdown', ${IN_3_DAYS}, NULL, 1, 0, NULL, ${AGO_7_DAYS}, NULL, 'c0000000-0001-7000-8000-000000000001', 'next_action', NULL, NULL, NULL, NULL, 'q2', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0011-7000-8000-000000000003', 'Clean out garage — donate old gear',              'Box up old camping stuff, kids bikes, broken tools', 'markdown', ${IN_7_DAYS}, NULL, 2, 0, NULL, ${AGO_10_DAYS}, NULL, 'c0000000-0001-7000-8000-000000000002', 'next_action', NULL, NULL, NULL, NULL, 'q4', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0011-7000-8000-000000000004', 'Prep slides for Thursday all-hands meeting',      'Include Q1 metrics, team wins, and roadmap preview', 'markdown', ${IN_2_DAYS}, NULL, 3, 0, NULL, ${YESTERDAY}, NULL, 'c0000000-0001-7000-8000-000000000005', 'next_action', NULL, NULL, NULL, NULL, 'q1', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0011-7000-8000-000000000005', 'Call insurance company about claim #8829-A',      'Reference claim number. Ask about timeline.', 'markdown', ${TOMORROW}, NULL, 4, 0, NULL, ${YESTERDAY}, NULL, 'c0000000-0001-7000-8000-000000000004', 'next_action', NULL, NULL, NULL, NULL, 'q2', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0011-7000-8000-000000000006', 'Meal prep for the week',                          'Sunday batch cooking. Check freezer inventory first.', 'markdown', ${TODAY_START}, NULL, 5, 0, NULL, ${AGO_3_DAYS}, NULL, 'c0000000-0001-7000-8000-000000000002', 'next_action', NULL, NULL, 'FREQ=WEEKLY;BYDAY=SU', 'fixed', 'q2', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0011-7000-8000-000000000007', 'Water indoor plants',                             '', 'markdown', ${TOMORROW}, NULL, 6, 0, NULL, ${AGO_3_DAYS}, NULL, 'c0000000-0001-7000-8000-000000000002', 'next_action', NULL, NULL, 'FREQ=WEEKLY;BYDAY=MO,TH', 'fixed', 'q4', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0011-7000-8000-000000000008', 'Back up laptop to external drive',                '', 'markdown', ${IN_3_DAYS}, NULL, 7, 0, NULL, ${AGO_7_DAYS}, NULL, 'c0000000-0001-7000-8000-000000000001', 'next_action', NULL, NULL, 'FREQ=MONTHLY;BYMONTHDAY=1', 'fixed', 'q2', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0011-7000-8000-000000000009', 'Renew gym membership before it lapses',           'Current membership expires end of month', 'markdown', ${IN_21_DAYS}, NULL, 8, 0, NULL, ${AGO_7_DAYS}, NULL, 'c0000000-0001-7000-8000-000000000006', 'next_action', NULL, NULL, NULL, NULL, 'q2', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0011-7000-8000-000000000010', 'Send thank-you note to the Hendersons',           'For the dinner party last weekend', 'markdown', ${IN_2_DAYS}, NULL, 9, 0, NULL, ${YESTERDAY}, NULL, 'c0000000-0001-7000-8000-000000000006', 'next_action', NULL, NULL, NULL, NULL, 'q3', 0, '${HLC}', '${NODE_ID}', '${HLC}');

-- ─── OVERDUE TASKS (4 tasks — past due dates) ──────────────────
INSERT INTO tasks (id, title, notes, notes_format, due_date, defer_date, sort_order, is_completed, completed_at, created_at, project_id, context_id, status, waiting_for_person, waiting_for_date, recurrence_rule, recurrence_type, eisenhower_quadrant, is_deleted, hlc, node_id, modified) VALUES
  ('t0000000-0012-7000-8000-000000000001', 'Submit expense report for Feb travel',            'Receipts in Google Drive/Expenses/Feb2026', 'markdown', ${AGO_3_DAYS}, NULL, 0, 0, NULL, ${AGO_14_DAYS}, NULL, 'c0000000-0001-7000-8000-000000000001', 'next_action', NULL, NULL, NULL, NULL, 'q1', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0012-7000-8000-000000000002', 'Reply to vendor proposal email',                  'They need a decision by EOW or the pricing expires', 'markdown', ${YESTERDAY}, NULL, 1, 0, NULL, ${AGO_7_DAYS}, NULL, 'c0000000-0001-7000-8000-000000000001', 'next_action', NULL, NULL, NULL, NULL, 'q1', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0012-7000-8000-000000000003', 'Pay quarterly estimated taxes',                   'Q1 estimated payment due March 15', 'markdown', ${AGO_7_DAYS}, NULL, 2, 0, NULL, ${AGO_21_DAYS}, 'b0000000-0001-7000-8000-000000000005', 'c0000000-0001-7000-8000-000000000001', 'next_action', NULL, NULL, NULL, NULL, 'q1', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0012-7000-8000-000000000004', 'RSVP for team offsite event',                     'Need dietary preferences too', 'markdown', ${AGO_2_DAYS}, NULL, 3, 0, NULL, ${AGO_10_DAYS}, NULL, 'c0000000-0001-7000-8000-000000000001', 'next_action', NULL, NULL, NULL, NULL, 'q2', 0, '${HLC}', '${NODE_ID}', '${HLC}');

-- ─── DEFERRED TASKS (next actions with defer_date in future) ────
INSERT INTO tasks (id, title, notes, notes_format, due_date, defer_date, sort_order, is_completed, completed_at, created_at, project_id, context_id, status, waiting_for_person, waiting_for_date, recurrence_rule, recurrence_type, eisenhower_quadrant, is_deleted, hlc, node_id, modified) VALUES
  ('t0000000-0013-7000-8000-000000000001', 'Book flights for summer vacation',                'Check Southwest and United. Flexible dates mid-July.', 'markdown', ${IN_30_DAYS}, ${IN_14_DAYS}, 0, 0, NULL, ${AGO_3_DAYS}, NULL, 'c0000000-0001-7000-8000-000000000001', 'next_action', NULL, NULL, NULL, NULL, 'q3', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0013-7000-8000-000000000002', 'Start packing non-essentials for move',           'Defer until 2 weeks before move date', 'markdown', NULL, ${IN_7_DAYS}, 1, 0, NULL, ${AGO_3_DAYS}, 'b0000000-0001-7000-8000-000000000009', 'c0000000-0001-7000-8000-000000000002', 'next_action', NULL, NULL, NULL, NULL, 'q2', 0, '${HLC}', '${NODE_ID}', '${HLC}');

-- ─── WAITING FOR (7 tasks) ──────────────────────────────────────
INSERT INTO tasks (id, title, notes, notes_format, due_date, defer_date, sort_order, is_completed, completed_at, created_at, project_id, context_id, status, waiting_for_person, waiting_for_date, recurrence_rule, recurrence_type, eisenhower_quadrant, is_deleted, hlc, node_id, modified) VALUES
  ('t0000000-0014-7000-8000-000000000001', 'Logo concepts from designer',                    'Asked for 3 options in different styles — playful, corporate, minimal', 'markdown', ${IN_3_DAYS}, NULL, 0, 0, NULL, ${AGO_10_DAYS}, 'b0000000-0001-7000-8000-000000000001', NULL, 'waiting_for', 'Alex (Designer)',   ${AGO_7_DAYS},  NULL, NULL, 'q2', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0014-7000-8000-000000000002', 'Contractor quote for kitchen countertops',        'Sent measurements and photos. Promised response within a week.', 'markdown', NULL, NULL, 1, 0, NULL, ${AGO_14_DAYS}, 'b0000000-0001-7000-8000-000000000003', NULL, 'waiting_for', 'Mike (Contractor)', ${AGO_14_DAYS}, NULL, NULL, 'q2', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0014-7000-8000-000000000003', 'HR feedback on onboarding program draft',         'Submitted v1 draft three weeks ago. No response yet.', 'markdown', ${IN_7_DAYS}, NULL, 2, 0, NULL, ${AGO_21_DAYS}, 'b0000000-0001-7000-8000-000000000002', NULL, 'waiting_for', 'Jamie (HR)',        ${AGO_21_DAYS}, NULL, NULL, 'q2', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0014-7000-8000-000000000004', 'Reimbursement for conference ticket',             'Submitted expense report via Concur on Feb 5', 'markdown', NULL, NULL, 3, 0, NULL, ${AGO_30_DAYS}, NULL, NULL, 'waiting_for', 'Finance Dept',      ${AGO_30_DAYS}, NULL, NULL, 'q3', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0014-7000-8000-000000000005', 'Book recommendation list from Pat',               'She said she would text me her top 10', 'markdown', NULL, NULL, 4, 0, NULL, ${AGO_5_DAYS}, NULL, NULL, 'waiting_for', 'Pat',               ${AGO_5_DAYS},  NULL, NULL, 'q4', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0014-7000-8000-000000000006', 'Landlord to fix broken dishwasher',               'Reported via maintenance portal. Ticket #4421.', 'markdown', NULL, NULL, 5, 0, NULL, ${AGO_10_DAYS}, NULL, NULL, 'waiting_for', 'Building Mgmt',     ${AGO_10_DAYS}, NULL, NULL, 'q2', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0014-7000-8000-000000000007', 'Tax documents from freelance client',             'They said 1099 would be mailed by end of Feb', 'markdown', NULL, NULL, 6, 0, NULL, ${AGO_14_DAYS}, 'b0000000-0001-7000-8000-000000000005', NULL, 'waiting_for', 'Acme Corp',         ${AGO_14_DAYS}, NULL, NULL, 'q1', 0, '${HLC}', '${NODE_ID}', '${HLC}');

-- ─── SOMEDAY / MAYBE (10 tasks) ────────────────────────────────
INSERT INTO tasks (id, title, notes, notes_format, due_date, defer_date, sort_order, is_completed, completed_at, created_at, project_id, context_id, status, waiting_for_person, waiting_for_date, recurrence_rule, recurrence_type, eisenhower_quadrant, is_deleted, hlc, node_id, modified) VALUES
  ('t0000000-0015-7000-8000-000000000001', 'Learn woodworking basics',                       'Local community college has a weekend course — 200 bucks', 'markdown', NULL, NULL, 0, 0, NULL, ${AGO_45_DAYS}, NULL, NULL, 'someday', NULL, NULL, NULL, NULL, 'q4', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0015-7000-8000-000000000002', 'Build a home NAS server',                        'TrueNAS vs Unraid comparison. Old PC could work as base.', 'markdown', NULL, NULL, 1, 0, NULL, ${AGO_30_DAYS}, NULL, NULL, 'someday', NULL, NULL, NULL, NULL, 'q4', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0015-7000-8000-000000000003', 'Take a pottery class',                           'The studio on Main Street has Saturday morning sessions', 'markdown', NULL, NULL, 2, 0, NULL, ${AGO_21_DAYS}, NULL, NULL, 'someday', NULL, NULL, NULL, NULL, 'q4', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0015-7000-8000-000000000004', 'Research electric vehicles — lease vs buy',       'Compare Model 3, Ioniq 5, ID.4. Factor in tax credits.', 'markdown', NULL, NULL, 3, 0, NULL, ${AGO_14_DAYS}, NULL, NULL, 'someday', NULL, NULL, NULL, NULL, 'q3', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0015-7000-8000-000000000005', 'Plan a trip to Japan',                            'Cherry blossom season (late March - mid April). 2-week itinerary.', 'markdown', NULL, NULL, 4, 0, NULL, ${AGO_14_DAYS}, NULL, NULL, 'someday', NULL, NULL, NULL, NULL, 'q4', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0015-7000-8000-000000000006', 'Write a short sci-fi story about time loops',     'Premise: developer who keeps reliving the same sprint', 'markdown', NULL, NULL, 5, 0, NULL, ${AGO_7_DAYS}, NULL, NULL, 'someday', NULL, NULL, NULL, NULL, 'q4', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0015-7000-8000-000000000007', 'Try a 30-day meditation challenge',               'Headspace vs Waking Up vs just a timer', 'markdown', NULL, NULL, 6, 0, NULL, ${AGO_7_DAYS}, NULL, NULL, 'someday', NULL, NULL, NULL, NULL, 'q4', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0015-7000-8000-000000000008', 'Set up a home weather station',                   'Ambient Weather WS-2902 looks good. Integrates with Home Assistant.', 'markdown', NULL, NULL, 7, 0, NULL, ${AGO_5_DAYS}, NULL, NULL, 'someday', NULL, NULL, NULL, NULL, 'q4', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0015-7000-8000-000000000009', 'Learn to make sourdough bread',                   'Need a starter — ask neighbor if they can share some', 'markdown', NULL, NULL, 8, 0, NULL, ${AGO_3_DAYS}, NULL, NULL, 'someday', NULL, NULL, NULL, NULL, 'q4', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0015-7000-8000-000000000010', 'Organize a neighborhood block party',             'Summer would be ideal. Check HOA rules first.', 'markdown', NULL, NULL, 9, 0, NULL, ${AGO_3_DAYS}, NULL, NULL, 'someday', NULL, NULL, NULL, NULL, 'q4', 0, '${HLC}', '${NODE_ID}', '${HLC}');

-- ─── STALLED PROJECT TASKS — Garden (created long ago, no activity) ──
INSERT INTO tasks (id, title, notes, notes_format, due_date, defer_date, sort_order, is_completed, completed_at, created_at, project_id, context_id, status, waiting_for_person, waiting_for_date, recurrence_rule, recurrence_type, eisenhower_quadrant, is_deleted, hlc, node_id, modified) VALUES
  ('t0000000-0016-7000-8000-000000000001', 'Research raised bed dimensions for backyard',     'Standard is 4x8 but check available space', 'markdown', NULL, NULL, 0, 0, NULL, ${AGO_30_DAYS}, 'b0000000-0001-7000-8000-000000000007', 'c0000000-0001-7000-8000-000000000001', 'next_action', NULL, NULL, NULL, NULL, 'q3', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0016-7000-8000-000000000002', 'Order seeds from Burpee catalog',                 'Tomatoes, peppers, basil, zucchini, sunflowers', 'markdown', NULL, NULL, 1, 0, NULL, ${AGO_30_DAYS}, 'b0000000-0001-7000-8000-000000000007', 'c0000000-0001-7000-8000-000000000001', 'next_action', NULL, NULL, NULL, NULL, 'q3', 0, '${HLC}', '${NODE_ID}', '${HLC}');

-- ─── COMPLETED TASKS (12 — for Logbook variety) ────────────────
INSERT INTO tasks (id, title, notes, notes_format, due_date, defer_date, sort_order, is_completed, completed_at, created_at, project_id, context_id, status, waiting_for_person, waiting_for_date, recurrence_rule, recurrence_type, eisenhower_quadrant, is_deleted, hlc, node_id, modified) VALUES
  ('t0000000-0017-7000-8000-000000000001', 'Set up project Slack channel',                   '', 'markdown', NULL, NULL, 0, 1, ${YESTERDAY}, ${AGO_10_DAYS}, 'b0000000-0001-7000-8000-000000000001', 'c0000000-0001-7000-8000-000000000001', 'next_action', NULL, NULL, NULL, NULL, 'q2', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0017-7000-8000-000000000002', 'Create shared Google Drive folder for website docs', '', 'markdown', NULL, NULL, 1, 1, ${YESTERDAY}, ${AGO_10_DAYS}, 'b0000000-0001-7000-8000-000000000001', 'c0000000-0001-7000-8000-000000000001', 'next_action', NULL, NULL, NULL, NULL, 'q3', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0017-7000-8000-000000000003', 'Buy groceries for the week',                     '', 'markdown', NULL, NULL, 2, 1, ${YESTERDAY}, ${AGO_5_DAYS}, NULL, 'c0000000-0001-7000-8000-000000000003', 'next_action', NULL, NULL, NULL, NULL, 'q2', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0017-7000-8000-000000000004', 'Schedule annual physical with Dr. Chen',         '', 'markdown', NULL, NULL, 3, 1, ${AGO_3_DAYS}, ${AGO_14_DAYS}, NULL, 'c0000000-0001-7000-8000-000000000004', 'next_action', NULL, NULL, NULL, NULL, 'q2', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0017-7000-8000-000000000005', 'Fix leaky kitchen faucet',                       'Replaced washer and tightened connections', 'markdown', NULL, NULL, 4, 1, ${AGO_3_DAYS}, ${AGO_14_DAYS}, 'b0000000-0001-7000-8000-000000000003', 'c0000000-0001-7000-8000-000000000002', 'next_action', NULL, NULL, NULL, NULL, 'q2', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0017-7000-8000-000000000006', 'Run 3 miles — easy recovery pace',               'Completed: 28:15 total. Felt good.', 'markdown', NULL, NULL, 5, 1, ${AGO_3_DAYS}, ${AGO_7_DAYS}, 'b0000000-0001-7000-8000-000000000004', 'c0000000-0001-7000-8000-000000000006', 'next_action', NULL, NULL, NULL, NULL, 'q2', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0017-7000-8000-000000000007', 'Review and sign updated lease agreement',        '', 'markdown', NULL, NULL, 6, 1, ${AGO_5_DAYS}, ${AGO_14_DAYS}, 'b0000000-0001-7000-8000-000000000009', 'c0000000-0001-7000-8000-000000000002', 'next_action', NULL, NULL, NULL, NULL, 'q1', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0017-7000-8000-000000000008', 'Set up auto-pay for new apartment',              '', 'markdown', NULL, NULL, 7, 1, ${AGO_5_DAYS}, ${AGO_10_DAYS}, 'b0000000-0001-7000-8000-000000000009', 'c0000000-0001-7000-8000-000000000001', 'next_action', NULL, NULL, NULL, NULL, 'q2', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0017-7000-8000-000000000009', 'Complete Rust Book chapters 1-3',                 'Done! Covered basics, guessing game, common concepts.', 'markdown', NULL, NULL, 8, 1, ${AGO_7_DAYS}, ${AGO_21_DAYS}, 'b0000000-0001-7000-8000-000000000010', 'c0000000-0001-7000-8000-000000000001', 'next_action', NULL, NULL, NULL, NULL, 'q2', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0017-7000-8000-000000000010', 'File Q4 estimated taxes',                        '', 'markdown', NULL, NULL, 9, 1, ${AGO_60_DAYS}, ${AGO_60_DAYS}, 'b0000000-0001-7000-8000-000000000005', 'c0000000-0001-7000-8000-000000000001', 'next_action', NULL, NULL, NULL, NULL, 'q1', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0017-7000-8000-000000000011', 'Vacuum and mop the whole house',                 '', 'markdown', NULL, NULL, 10, 1, ${AGO_2_DAYS}, ${AGO_7_DAYS}, NULL, 'c0000000-0001-7000-8000-000000000002', 'next_action', NULL, NULL, 'FREQ=WEEKLY;BYDAY=SA', 'fixed', 'q4', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('t0000000-0017-7000-8000-000000000012', 'Send birthday card to Uncle Frank',              '', 'markdown', NULL, NULL, 11, 1, ${AGO_3_DAYS}, ${AGO_7_DAYS}, NULL, 'c0000000-0001-7000-8000-000000000003', 'next_action', NULL, NULL, NULL, NULL, 'q3', 0, '${HLC}', '${NODE_ID}', '${HLC}');


-- ═══════════════════════════════════════════════════════════════════
-- SUBTASKS (24 subtasks across 6 parent tasks)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO subtasks (id, task_id, title, due_date, is_completed, sort_order, created_at, is_deleted, hlc, node_id, modified) VALUES
  -- Review wireframes (3 subtasks)
  ('s0000000-0001-7000-8000-000000000001', 't0000000-0002-7000-8000-000000000001', 'Check mobile responsive layouts',     NULL, 1, 0, ${AGO_3_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('s0000000-0001-7000-8000-000000000002', 't0000000-0002-7000-8000-000000000001', 'Review desktop navigation flow',      NULL, 0, 1, ${AGO_3_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('s0000000-0001-7000-8000-000000000003', 't0000000-0002-7000-8000-000000000001', 'Leave feedback in Figma comments',    NULL, 0, 2, ${AGO_3_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),

  -- Draft onboarding checklist (4 subtasks)
  ('s0000000-0002-7000-8000-000000000001', 't0000000-0003-7000-8000-000000000001', 'List all dev tools to install',       NULL, 1, 0, ${AGO_3_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('s0000000-0002-7000-8000-000000000002', 't0000000-0003-7000-8000-000000000001', 'Define week-1 learning goals',        NULL, 0, 1, ${AGO_3_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('s0000000-0002-7000-8000-000000000003', 't0000000-0003-7000-8000-000000000001', 'Identify good first-PR candidates',   NULL, 0, 2, ${AGO_3_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('s0000000-0002-7000-8000-000000000004', 't0000000-0003-7000-8000-000000000001', 'Schedule buddy lunches weeks 1-4',    NULL, 0, 3, ${AGO_3_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),

  -- Gather W-2 forms (3 subtasks)
  ('s0000000-0003-7000-8000-000000000001', 't0000000-0006-7000-8000-000000000001', 'Download W-2 from ADP portal',        NULL, 0, 0, ${AGO_7_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('s0000000-0003-7000-8000-000000000002', 't0000000-0006-7000-8000-000000000001', 'Get 1099-INT from Chase',             NULL, 0, 1, ${AGO_7_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('s0000000-0003-7000-8000-000000000003', 't0000000-0006-7000-8000-000000000001', 'Check for 1099-DIV from Fidelity',    NULL, 0, 2, ${AGO_7_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),

  -- Prep all-hands slides (4 subtasks)
  ('s0000000-0004-7000-8000-000000000001', 't0000000-0011-7000-8000-000000000004', 'Pull Q1 revenue numbers from dashboard', NULL, 0, 0, ${YESTERDAY}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('s0000000-0004-7000-8000-000000000002', 't0000000-0011-7000-8000-000000000004', 'Add team shoutouts slide',            NULL, 0, 1, ${YESTERDAY}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('s0000000-0004-7000-8000-000000000003', 't0000000-0011-7000-8000-000000000004', 'Add roadmap preview for Q2',          NULL, 0, 2, ${YESTERDAY}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('s0000000-0004-7000-8000-000000000004', 't0000000-0011-7000-8000-000000000004', 'Review with manager before sending',  NULL, 0, 3, ${YESTERDAY}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),

  -- Performance review presentation (3 subtasks)
  ('s0000000-0005-7000-8000-000000000001', 't0000000-0008-7000-8000-000000000003', 'Compile crash rate trend chart',      NULL, 0, 0, ${AGO_3_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('s0000000-0005-7000-8000-000000000002', 't0000000-0008-7000-8000-000000000003', 'Write executive summary slide',       NULL, 0, 1, ${AGO_3_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('s0000000-0005-7000-8000-000000000003', 't0000000-0008-7000-8000-000000000003', 'Include team growth areas section',   NULL, 0, 2, ${AGO_3_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),

  -- Move to apartment — get boxes (3 subtasks)
  ('s0000000-0006-7000-8000-000000000001', 't0000000-0009-7000-8000-000000000001', 'Buy packing tape and markers',        NULL, 1, 0, ${AGO_3_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('s0000000-0006-7000-8000-000000000002', 't0000000-0009-7000-8000-000000000001', 'Get bubble wrap for fragile items',   NULL, 0, 1, ${AGO_3_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('s0000000-0006-7000-8000-000000000003', 't0000000-0009-7000-8000-000000000001', 'Pick up wardrobe boxes',              NULL, 0, 2, ${AGO_3_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),

  -- Rust chapters (4 subtasks)
  ('s0000000-0007-7000-8000-000000000001', 't0000000-0010-7000-8000-000000000001', 'Read chapter 4: Understanding Ownership', NULL, 0, 0, ${AGO_5_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('s0000000-0007-7000-8000-000000000002', 't0000000-0010-7000-8000-000000000001', 'Do ownership exercises',                  NULL, 0, 1, ${AGO_5_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('s0000000-0007-7000-8000-000000000003', 't0000000-0010-7000-8000-000000000001', 'Read chapter 5: Structs',                 NULL, 0, 2, ${AGO_5_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('s0000000-0007-7000-8000-000000000004', 't0000000-0010-7000-8000-000000000001', 'Read chapter 6: Enums and Pattern Match', NULL, 0, 3, ${AGO_5_DAYS}, 0, '${HLC}', '${NODE_ID}', '${HLC}');


-- ═══════════════════════════════════════════════════════════════════
-- TASK_TAGS (30 associations)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO task_tags (id, task_id, tag_id, is_deleted, hlc, node_id, modified) VALUES
  -- Deep Work
  ('tt000000-0001-7000-8000-000000000001', 't0000000-0002-7000-8000-000000000001', 'd0000000-0001-7000-8000-000000000003', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('tt000000-0001-7000-8000-000000000002', 't0000000-0002-7000-8000-000000000002', 'd0000000-0001-7000-8000-000000000003', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('tt000000-0001-7000-8000-000000000003', 't0000000-0007-7000-8000-000000000002', 'd0000000-0001-7000-8000-000000000003', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('tt000000-0001-7000-8000-000000000004', 't0000000-0011-7000-8000-000000000004', 'd0000000-0001-7000-8000-000000000003', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('tt000000-0001-7000-8000-000000000005', 't0000000-0010-7000-8000-000000000001', 'd0000000-0001-7000-8000-000000000003', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('tt000000-0001-7000-8000-000000000006', 't0000000-0008-7000-8000-000000000003', 'd0000000-0001-7000-8000-000000000003', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  -- Creative
  ('tt000000-0002-7000-8000-000000000001', 't0000000-0002-7000-8000-000000000003', 'd0000000-0001-7000-8000-000000000005', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('tt000000-0002-7000-8000-000000000002', 't0000000-0007-7000-8000-000000000002', 'd0000000-0001-7000-8000-000000000005', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('tt000000-0002-7000-8000-000000000003', 't0000000-0015-7000-8000-000000000006', 'd0000000-0001-7000-8000-000000000005', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  -- Urgent
  ('tt000000-0003-7000-8000-000000000001', 't0000000-0006-7000-8000-000000000001', 'd0000000-0001-7000-8000-000000000001', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('tt000000-0003-7000-8000-000000000002', 't0000000-0012-7000-8000-000000000001', 'd0000000-0001-7000-8000-000000000001', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('tt000000-0003-7000-8000-000000000003', 't0000000-0012-7000-8000-000000000002', 'd0000000-0001-7000-8000-000000000001', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('tt000000-0003-7000-8000-000000000004', 't0000000-0011-7000-8000-000000000004', 'd0000000-0001-7000-8000-000000000001', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('tt000000-0003-7000-8000-000000000005', 't0000000-0009-7000-8000-000000000001', 'd0000000-0001-7000-8000-000000000001', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  -- Quick Win
  ('tt000000-0004-7000-8000-000000000001', 't0000000-0011-7000-8000-000000000001', 'd0000000-0001-7000-8000-000000000002', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('tt000000-0004-7000-8000-000000000002', 't0000000-0011-7000-8000-000000000002', 'd0000000-0001-7000-8000-000000000002', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('tt000000-0004-7000-8000-000000000003', 't0000000-0011-7000-8000-000000000010', 'd0000000-0001-7000-8000-000000000002', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('tt000000-0004-7000-8000-000000000004', 't0000000-0012-7000-8000-000000000004', 'd0000000-0001-7000-8000-000000000002', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  -- Meeting
  ('tt000000-0005-7000-8000-000000000001', 't0000000-0003-7000-8000-000000000002', 'd0000000-0001-7000-8000-000000000007', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('tt000000-0005-7000-8000-000000000002', 't0000000-0011-7000-8000-000000000004', 'd0000000-0001-7000-8000-000000000007', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  -- Admin
  ('tt000000-0006-7000-8000-000000000001', 't0000000-0003-7000-8000-000000000001', 'd0000000-0001-7000-8000-000000000006', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('tt000000-0006-7000-8000-000000000002', 't0000000-0006-7000-8000-000000000002', 'd0000000-0001-7000-8000-000000000006', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('tt000000-0006-7000-8000-000000000003', 't0000000-0012-7000-8000-000000000001', 'd0000000-0001-7000-8000-000000000006', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('tt000000-0006-7000-8000-000000000004', 't0000000-0009-7000-8000-000000000003', 'd0000000-0001-7000-8000-000000000006', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  -- Blocked
  ('tt000000-0007-7000-8000-000000000001', 't0000000-0002-7000-8000-000000000004', 'd0000000-0001-7000-8000-000000000004', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  -- Learning
  ('tt000000-0008-7000-8000-000000000001', 't0000000-0010-7000-8000-000000000001', 'd0000000-0001-7000-8000-000000000008', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('tt000000-0008-7000-8000-000000000002', 't0000000-0010-7000-8000-000000000002', 'd0000000-0001-7000-8000-000000000008', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('tt000000-0008-7000-8000-000000000003', 't0000000-0015-7000-8000-000000000001', 'd0000000-0001-7000-8000-000000000008', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('tt000000-0008-7000-8000-000000000004', 't0000000-0015-7000-8000-000000000003', 'd0000000-0001-7000-8000-000000000008', 0, '${HLC}', '${NODE_ID}', '${HLC}'),
  ('tt000000-0008-7000-8000-000000000005', 't0000000-0007-7000-8000-000000000001', 'd0000000-0001-7000-8000-000000000008', 0, '${HLC}', '${NODE_ID}', '${HLC}');


-- ═══════════════════════════════════════════════════════════════════
-- SETTINGS
-- ═══════════════════════════════════════════════════════════════════
INSERT OR REPLACE INTO settings (key, value) VALUES
  ('theme_mode', 'system'),
  ('density', 'comfortable'),
  ('review_day', 'sunday');

SQL

# ─── Summary ─────────────────────────────────────────────────────
echo ""
echo "=== Demo data seeded ==="
sqlite3 "$DB_PATH" <<'COUNTS'
SELECT '  Areas:        ' || COUNT(*) FROM areas       WHERE is_deleted = 0;
SELECT '  Contexts:     ' || COUNT(*) FROM contexts    WHERE is_deleted = 0;
SELECT '  Tags:         ' || COUNT(*) FROM tags        WHERE is_deleted = 0;
SELECT '  Projects:     ' || COUNT(*) FROM projects    WHERE is_deleted = 0;
SELECT '  Tasks total:  ' || COUNT(*) FROM tasks       WHERE is_deleted = 0;
SELECT '    Inbox:      ' || COUNT(*) FROM tasks WHERE status = 'inbox'        AND is_completed = 0 AND is_deleted = 0;
SELECT '    Next Action:' || COUNT(*) FROM tasks WHERE status = 'next_action'  AND is_completed = 0 AND is_deleted = 0;
SELECT '    Waiting For:' || COUNT(*) FROM tasks WHERE status = 'waiting_for'  AND is_completed = 0 AND is_deleted = 0;
SELECT '    Someday:    ' || COUNT(*) FROM tasks WHERE status = 'someday'      AND is_completed = 0 AND is_deleted = 0;
SELECT '    Overdue:    ' || COUNT(*) FROM tasks WHERE status = 'next_action'  AND is_completed = 0 AND is_deleted = 0 AND due_date IS NOT NULL AND due_date < strftime('%s','now');
SELECT '    Completed:  ' || COUNT(*) FROM tasks WHERE is_completed = 1        AND is_deleted = 0;
SELECT '  Subtasks:     ' || COUNT(*) FROM subtasks    WHERE is_deleted = 0;
SELECT '  Task-Tags:    ' || COUNT(*) FROM task_tags   WHERE is_deleted = 0;
COUNTS
echo ""
echo "Backup at: $BACKUP_PATH"
echo "Launch the app to see your demo data!"
