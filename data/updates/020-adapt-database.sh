#!/bin/bash
echo "ALTER TABLE Sessions DROP FOREIGN KEY FK_Sessions_crx2fasession_id" | mariadb CRX
echo "ALTER TABLE Sessions DROP crx2fasession_id;" | mariadb CRX
echo "ALTER TABLE Sessions MODIFY validUntil timestamp;" | mariadb CRX
echo "ALTER TABLE Sessions MODIFY validFrom timestamp;" | mariadb CRX
echo "ALTER TABLE Crx2faSessions DROP FOREIGN KEY  FK_Sessions_session_id;" | mariadb CRX
echo "ALTER TABLE Crx2faSessions DROP session_id;" | mariadb CRX
echo "ALTER TABLE Users RENAME COLUMN telefonNumber TO telephoneNumber;" | mariadb CRX
echo "ALTER TABLE PositiveLists DROP subject;" | mariadb CRX
echo "update Users set role='sysadmins' where uid='cephalix';" | mariadb  CRX

