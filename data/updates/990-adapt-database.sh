#!/bin/bash
echo "ALTER TABLE Sessions DROP FOREIGN KEY FK_Sessions_crx2fasession_id" | /usr/bin/mariadb CRX
echo "ALTER TABLE Sessions DROP crx2fasession_id;" | /usr/bin/mariadb CRX
echo "ALTER TABLE Sessions MODIFY validUntil timestamp;" | /usr/bin/mariadb CRX
echo "ALTER TABLE Sessions MODIFY validFrom timestamp;" | /usr/bin/mariadb CRX
echo "ALTER TABLE Crx2faSessions DROP FOREIGN KEY  FK_Sessions_session_id;" | /usr/bin/mariadb CRX
echo "ALTER TABLE Crx2faSessions DROP session_id;" | /usr/bin/mariadb CRX
echo "ALTER TABLE Users RENAME COLUMN telefonNumber TO telephoneNumber;" | /usr/bin/mariadb CRX
echo 'DELETE FROM Enumerates WHERE value='education.groups';'| /usr/bin/mariadb CRX
echo 'DELETE FROM Acls WHERE Acl='education.groups';'| /usr/bin/mariadb CRX
echo 'DELETE FROM Enumerates WHERE value='education.guestusers';'| /usr/bin/mariadb CRX
echo 'DELETE FROM Acls WHERE Acl='education.guestusers';'| /usr/bin/mariadb CRX
echo 'DELETE FROM Enumerates WHERE value='education.rooms';'| /usr/bin/mariadb CRX
echo 'DELETE FROM Acls WHERE Acl='education.rooms';'| /usr/bin/mariadb CRX
echo 'DELETE FROM Enumerates WHERE value='education.users';'| /usr/bin/mariadb CRX
echo 'DELETE FROM Acls WHERE Acl='education.users';'| /usr/bin/mariadb CRX
echo 'DELETE FROM Enumerates WHERE value='user.guestusers';'| /usr/bin/mariadb CRX
echo 'DELETE FROM Acls WHERE Acl='user.guestusers';'| /usr/bin/mariadb CRX
