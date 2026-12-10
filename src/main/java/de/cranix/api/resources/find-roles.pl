#!/usr/bin/perl
use strict;

# Optional command line arguments are existing SQL files. ACL names which are
# already present in one of them are not printed again. This allows to append
# the generated inserts to these files without creating rows that violate the
# unique key of the Acls and Enumerates tables.
my %existing = ();
foreach my $file (@ARGV) {
	next unless -e $file;
	open( my $fh, '<', $file ) or next;
	while( my $line = <$fh> ) {
		if( $line =~ /name='apiAcl',value='([^']+)'/ || $line =~ /acl='([^']+)'/ ) {
			$existing{$1} = 1;
		}
	}
	close($fh);
}

my $ROLES=`grep \@RolesAllowed *`;

my @USERROLES  = ( 'students', 'teachers', 'sysadmins', 'workstations', 'guests' );
my @GROUPTYPES = ( 'primary', 'class', 'workgroup', 'guests' );

my $hroles = {};
$hroles->{'cephalix.support'} = 1;
my $forTeachers = {};
$forTeachers->{'crxnote.use'} = 1;
$forTeachers->{'calendar.use'} = 1;
my @forStudents = ('calendar.read', 'room.search', 'group.search', 'documents.search', 'documents.modify' );

my @out = ();

foreach( split /\n/, $ROLES )
{
	if(/\@RolesAllowed\("(.*)"\)/ )
	{
		if( $1 =~ /^2fa/ ) {
			next;
		}
		my $r = $1;
		$hroles->{$1} = 1;
		if( $r =~ /education/  || $r =~ /information/ || $r =~ /.search/ || $r =~ /documents/ ) {
			next if( $r =~ /softwares*/ );
			$forTeachers->{$r} = 1;
		}
	}

}
foreach( sort keys %$hroles )
{
	push @out, "INSERT INTO Enumerates SET name='apiAcl',value='$_';\n";
	#Roles which must not be activated immediately
	if( /mail.use|cephalix.support|crxticket/ ){
		next;
	}
	push @out, "INSERT INTO Acls SET group_id=1,acl='$_',allowed='Y';\n";
}

foreach( sort keys %$forTeachers )
{
	push @out, "INSERT INTO Acls SET group_id=2,acl='$_',allowed='Y';\n";
}
foreach( sort @forStudents )
{
	push @out, "INSERT INTO Acls SET group_id=3,acl='$_',allowed='Y';\n";
}
foreach( @USERROLES ) {
	push @out, "INSERT INTO Enumerates SET name='apiAcl',value='user.add.$_';\n";
	push @out, "INSERT INTO Enumerates SET name='apiAcl',value='user.delete.$_';\n";
	push @out, "INSERT INTO Enumerates SET name='apiAcl',value='user.modify.$_';\n";
}
foreach( @GROUPTYPES ) {
	push @out, "INSERT INTO Enumerates SET name='apiAcl',value='group.add.$_';\n";
	push @out, "INSERT INTO Enumerates SET name='apiAcl',value='group.delete.$_';\n";
	push @out, "INSERT INTO Enumerates SET name='apiAcl',value='group.modify.$_';\n";
}
push @out, "INSERT INTO Acls SET group_id=2,acl='group.add.guests',allowed='Y';\n";
push @out, "INSERT INTO Acls SET group_id=2,acl='user.add.guests',allowed='Y';\n";
push @out, "INSERT INTO Acls SET group_id=2,acl='group.add.workgroup',allowed='Y';\n";
push @out, "INSERT INTO Acls SET group_id=2,acl='group.delete.workgroup',allowed='Y';\n";
push @out, "INSERT INTO Acls SET group_id=2,acl='group.modify.workgroup',allowed='Y';\n";

# Do not print ACLs whose name is already present in one of the given files.
foreach my $line (@out) {
	if( $line =~ /name='apiAcl',value='([^']+)'/ || $line =~ /acl='([^']+)'/ ) {
		next if $existing{$1};
	}
	print $line;
}
