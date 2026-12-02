#!/bin/bash
# The unique key UNQ_Acls_0 (acl, group_id, user_id) can not prevent duplicated
# acls when group_id or user_id is NULL, because MySQL/MariaDB treat every NULL
# as distinct. Such duplicates make an acl appear several times for the same
# group or user. Remove them, keeping the allowed row (or the oldest one).
echo "DELETE a1 FROM Acls a1 INNER JOIN Acls a2
  ON  a1.acl      <=> a2.acl
  AND a1.group_id <=> a2.group_id
  AND a1.user_id  <=> a2.user_id
  AND a2.id < a1.id
  AND ( a1.allowed <=> a2.allowed OR a2.allowed = 'Y' );" | /usr/bin/mariadb CRX

