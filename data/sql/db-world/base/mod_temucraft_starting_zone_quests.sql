-- mod-temucraft-starting-zone: starting-zone quests open to the whole faction, so a character that begins in another
-- race's zone gets its quests too. Quests limited to some races of one faction become open to that faction.
-- The old masks are kept in mod_temucraft_starting_zone_quest_backup (first run only).
-- Zones and their starting subzones (many first quests are sorted under the subzone, e.g. "Reclaiming Sunstrider
-- Isle" 8325 under Sunstrider Isle 3431): Elwynn 12 / Northshire 9, Dun Morogh 1 / Coldridge Valley 132,
-- Teldrassil 141 / Shadowglen 188, Azuremyst Isle 3524 / Ammen Vale 3526, Durotar 14 / Valley of Trials 363,
-- Tirisfal 85 / Deathknell 154, Mulgore 215 / Camp Narache 220, Eversong 3430 / Sunstrider Isle 3431.
-- Bits are only added (OR), so the custom races added by mod-temucraft's temucraft_quest_races_custom.sql and
-- mod-worgoblin-high-elf F-026 stay, whatever order these files run in. Safe to run again.
CREATE TABLE IF NOT EXISTS `mod_temucraft_starting_zone_quest_backup` (
  `ID` int unsigned NOT NULL, `AllowableRaces` int unsigned NOT NULL, PRIMARY KEY (`ID`)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
INSERT IGNORE INTO `mod_temucraft_starting_zone_quest_backup` (`ID`, `AllowableRaces`)
SELECT `ID`, `AllowableRaces` FROM `quest_template`
WHERE `QuestSortID` IN (12, 9, 1, 132, 141, 188, 3524, 3526, 14, 363, 85, 154, 215, 220, 3430, 3431) AND `AllowableRaces` <> 0;
-- 1101 = the Alliance stock races (1,3,4,7,11), 690 = the Horde stock races (2,5,6,8,10), 1791 = both.
-- Only the stock bits decide the faction; custom race bits (9, 12-30) are left as they are.
UPDATE `quest_template` q JOIN `mod_temucraft_starting_zone_quest_backup` b ON b.`ID` = q.`ID`
SET q.`AllowableRaces` = q.`AllowableRaces` | CASE
  WHEN (q.`AllowableRaces` & 1101) <> 0 AND (q.`AllowableRaces` & 1791 & ~1101) = 0 THEN 1101
  WHEN (q.`AllowableRaces` & 690) <> 0 AND (q.`AllowableRaces` & 1791 & ~690) = 0 THEN 690
  ELSE 0 END
WHERE q.`AllowableRaces` <> 0;
