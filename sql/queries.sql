---- Modifying Data
INSERT INTO cd.facilities (facid, name, membercost, guestcost, initialoutlay, monthlymaintenance)
VALUES (9, 'Spa', 20, 30, 1000000, 800);
-----
INSERT INTO facilities (facid, name, membercost, guestcost, initialoutlay, monthlymaintenance)
SELECT COALESCE(MAX(facid), -1) + 1, 'Spa', 20, 30, 1000000, 800
FROM facilities;
----
Update facilities set initialoutlay = 10000 where facid =1
----
UPDATE facilities
SET guestcost = (SELECT guestcost FROM facilities WHERE facid = 0) * 1.1,
    membercost = (SELECT membercost FROM facilities WHERE facid = 0) * 1.1
WHERE facid = 1
----
delete from cd.bookings
----
delete from cd.members where memid = 37
------

----Basics
SELECT facid, name, membercost, monthlymaintenance
FROM cd.facilities
WHERE membercost != 0 and membercost < monthlymaintenance/50;
------
Select * from cd.facilities where name like '%Tennis%'
-----
select * from cd.facilities where facid =1 or facid = 5
-----
SELECT memid, surname, firstname, joindate
FROM cd.members
WHERE joindate > '2012-09-01 00:00:00';
------
SELECT surname FROM cd.members
UNION
SELECT name FROM cd.facilities;
------
