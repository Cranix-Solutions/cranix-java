#!/bin/bash
/usr/bin/systemctl stop cranix-api-provider
sleep 2

OLD=$( echo "SHOW TABLES LIKE 'CrxNotices';" | /usr/bin/mariadb CRX | tail -n 1 )
NEW=$( echo "SHOW TABLES LIKE 'CrxNotes';"   | /usr/bin/mariadb CRX | tail -n 1 )
if [ -n "$OLD" ]; then
	if [ -z "$NEW" ]; then
		echo "RENAME TABLE CrxNotices TO CrxNotes;" | /usr/bin/mariadb CRX
	else
		ROWS=$( echo "SELECT COUNT(*) FROM CrxNotes;" | /usr/bin/mariadb CRX | tail -n 1 )
		if [ "$ROWS" = "0" ]; then
			echo "DROP TABLE CrxNotes;" | /usr/bin/mariadb CRX
			echo "RENAME TABLE CrxNotices TO CrxNotes;" | /usr/bin/mariadb CRX
		else
			echo "INSERT INTO CrxNotes SELECT * FROM CrxNotices;" | /usr/bin/mariadb CRX
			echo "DROP TABLE CrxNotices;" | /usr/bin/mariadb CRX
		fi
	fi
fi

NT=$( echo "DESCRIBE CrxNotes;" | /usr/bin/mariadb CRX | grep "^noticeType" | gawk '{ print $1 }' )
if [ -n "$NT" ]; then
	echo "ALTER TABLE CrxNotes RENAME COLUMN noticeType TO noteType;" | /usr/bin/mariadb CRX
fi

echo "UPDATE Enumerates SET name='noteType' WHERE name='noticeType';" | /usr/bin/mariadb CRX
echo "UPDATE Enumerates SET value='crxnote.use' WHERE name='apiAcl' AND value='crxnotice.use';" | /usr/bin/mariadb CRX
echo "UPDATE Acls SET acl='crxnote.use' WHERE acl='crxnotice.use';" | /usr/bin/mariadb CRX

/usr/bin/systemctl start cranix-api-provider
sleep 10
