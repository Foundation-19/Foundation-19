import fnmatch
import functools
import glob
import sys

reading = False

INTENTIONALLY_EXCLUDED = [
    r'code\__defines\~unit_testing.dm',
    r'code\controllers\evacuation\evacuation_site.dm',
    r'code\datums\uplink\deity\_defines.dm',
    r'code\datums\uplink\deity\deity_categories.dm',
    r'code\datums\uplink\deity\deity_items.dm',
    r'code\datums\uplink\deity\form_specific\narsie\basic.dm',
    r'code\datums\uplink\deity\form_specific\narsie\minions.dm',
    r'code\datums\uplink\deity\form_specific\narsie\sacrificing.dm',
    r'code\datums\uplink\deity\form_specific\wizard\single_charge.dm',
    r'code\datums\uplink\deity\form_specific\wizard\wizard_conjuration.dm',
    r'code\datums\uplink\deity\form_specific\wizard\wizard_transmutation.dm',
    r'code\datums\uplink\deity\general.dm',
    r'code\datums\uplink\deity\unlockable_categories.dm',
    r'code\game\gamemodes\events\holidays\AprilFools.dm',
    r'code\game\gamemodes\events\holidays\Easter.dm',
    r'code\game\gamemodes\events\holidays\Holidays.dm',
    r'code\modules\ai\__readme.dm',
    r'code\modules\lighting\__lighting_docs.dm',
    r'code\modules\lobby_music\_licenses.dm',
    r'code\modules\lobby_music\_lobby_music.dm',
    r'code\modules\lobby_music\days.dm',
    r'code\modules\lobby_music\foundation.dm',
    r'code\modules\lobby_music\hie.dm',
    r'code\modules\lobby_music\humanity.dm',
    r'code\modules\lobby_music\lithium.dm',
    r'code\modules\lobby_music\Perdition.dm',
    r'code\modules\lobby_music\std.dm',
    r'code\modules\multiz\zmimic\mimic_docs.dm',
    r'code\modules\overmap\README.dm',
    r'code\modules\tables\debug.dm',
    r'code\unit_tests\_template.dm',
    r'code\unit_tests\~unit_test_overrides.dm',
    r'code\unit_tests\~unit_test_subsystems.dm',
    r'code\unit_tests\~unit_test_types.dm',
    r'code\unit_tests\extension_tests.dm',
    r'code\unit_tests\override_tests.dm',
    r'code\client_macros.dm',
    r'code\__defines\minimap.dm',
    r'code\__defines\overrides.dm',
    r'code\game\gamemodes\changeling\modularchangling.dm',
    r'code\game\mecha\combat\combat.dm',
    r'code\game\objects\structures\mirror.dm',
    r'code\modules\mob\living\simple_animal\hostile\commanded\_command_defines.dm',
    r'code\modules\mob\living\simple_animal\hostile\commanded\bear_companion.dm',
    r'code\modules\mob\living\simple_animal\hostile\commanded\commanded.dm',
    r'code\modules\mob\living\simple_animal\hostile\commanded\nanomachines.dm',
    r'code\modules\mob\living\simple_animal\hostile\giant_spider\carrier.dm',
    r'code\modules\mob\living\simple_animal\hostile\giant_spider\electric.dm',
    r'code\modules\mob\living\simple_animal\hostile\giant_spider\tunneler.dm',
    r'code\modules\mob\living\simple_animal\hostile\giant_spider\webslinger.dm',
    r'code\modules\shuttles\_defines.dm',
    r'code\modules\spells\general\end_of_everything.dm',
    r'code\modules\virus2\centrifuge.dm',
]

# Intentionally excluded files (docs, disabled systems, tests).
# The validator will not flag these as missing includes.
FORBID_INCLUDE = [
    # Included by _unit_test.dm
    r'code/modules/unit_tests/[!_]*.dm',

    # Included by tgs/includes.dm
    r'code/modules/tgs/**/*.dm',
] + INTENTIONALLY_EXCLUDED

lines = []

for line in sys.stdin:
    line = line.strip()

    if line == "// BEGIN_INCLUDE":
        reading = True
        continue
    elif line == "// END_INCLUDE":
        break
    elif not reading:
        continue

    lines.append(line)

fail_no_include = False

for code_file in glob.glob("code/**/*.dm", recursive=True):
    dm_path = code_file.replace('/', '\\')

    included = f"#include \"{dm_path}\"" in lines
    forbid_include = False

    for forbid in FORBID_INCLUDE:
        if not fnmatch.fnmatch(code_file, forbid):
            continue

        forbid_include = True

        if included:
            print(f"{dm_path} should not be included")
            print(f"::error file={code_file},line=1,title=DME Validator::File should not be included")
            fail_no_include = True

    if forbid_include:
        continue

    if not included:
        print(f"{dm_path} is not included")
        print(f"::error file={code_file},line=1,title=DME Validator::File is not included")
        fail_no_include = True

if fail_no_include:
    sys.exit(1)

def compare_lines(a, b):
    # Remove initial include as well as the final quotation mark
    a = a[len("#include \""):-1].lower()
    b = b[len("#include \""):-1].lower()

    a_segments = a.split('\\')
    b_segments = b.split('\\')

    for (a_segment, b_segment) in zip(a_segments, b_segments):
        a_is_file = a_segment.endswith(".dm")
        b_is_file = b_segment.endswith(".dm")

        # code\something.dm will ALWAYS come before code\directory\something.dm
        if a_is_file and not b_is_file:
            return -1

        if b_is_file and not a_is_file:
            return 1

        # interface\something.dm will ALWAYS come after code\something.dm
        if a_segment != b_segment:
            return (a_segment > b_segment) - (a_segment < b_segment)

    raise f"Two lines were exactly the same ({a} vs. {b})"

sorted_lines = sorted(lines, key = functools.cmp_to_key(compare_lines))

for (index, line) in enumerate(lines):
    if sorted_lines[index] != line:
        print(f"The include at line {index + 1} is out of order ({line})")
        print(f"::error file=baystation12.dme,line={index+1},title=DME Validator::The include at line {index + 1} is out of order ({line})")
        sys.exit(1)
