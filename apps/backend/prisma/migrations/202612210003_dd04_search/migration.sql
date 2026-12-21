-- Existing keys are already NFC-normalized and lowercased using the Turkish locale.
UPDATE "Student"
SET "searchName" = translate("searchName", 'çğıöşü', 'cgiosu')
WHERE "searchName" ~ '[çğıöşü]';
