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

----- Joins
SELECT starttime from cd.bookings
INNER JOIN cd.members on cd.members.memid=cd.bookings.memid
where cd.members.firstname = 'David' and cd.members.surname = 'Farrell';
-----
SELECT starttime as start, name from cd.facilities
                                         INNER JOIN cd.bookings on cd.bookings.facid = cd.facilities.facid
where cd.bookings.starttime >= '2012-09-21' and cd.bookings.starttime<'2012-09-22'
  and cd.facilities.name LIKE '%Tennis %'
order by starttime;
------
SELECT
    mems.firstname AS memfname,
    mems.surname AS memsurname,
    recs.firstname AS recfname,
    recs.surname AS recsname
FROM cd.members AS mems
         LEFT OUTER JOIN cd.members AS recs
                         ON mems.recommendedby = recs.memid
ORDER BY memsurname, memfname;
-----
select distinct recs.firstname, recs.surname from cd.members as mems
left outer join cd.members as recs on mems.recommendedby = recs.memid
where recs.memid is not null
order by recs.surname;
------
-----Aggragate
------
select recommendedby, count(*) as count from cd.members
where recommendedby is not null

group by recommendedby
order by recommendedby;
------
select facid, sum(slots) as count from cd.bookings

group by facid
order by facid;
------
select facid, sum(slots) as count from cd.bookings
WHERE starttime >= '2012-09-01'
  AND starttime < '2012-10-01'

group by facid
order by count;
-----
SELECT
    facid,
    EXTRACT(MONTH FROM starttime) AS month,
    SUM(slots) AS "Total Slots"
FROM cd.bookings
WHERE starttime >= '2012-01-01'
  AND starttime < '2013-01-01'
GROUP BY facid, month
ORDER BY facid, month;
-------
select  count(distinct memid) as count from cd.bookings
;
------
select cd.members.surname, cd.members.firstname, cd.members.memid, min(cd.bookings.starttime) as starttime from cd.bookings
                                                                                                                    inner join cd.members on cd.members.memid = cd.bookings.memid
where cd.bookings.starttime > '2012-09-01'
group by cd.members.surname,
         cd.members.firstname,
         cd.members.memid
order by cd.members.memid;
------
SELECT (select count(*) from cd.members) AS count, firstname, surname
FROM cd.members
GROUP BY firstname, surname, joindate
order by joindate;
------
SELECT sum(count(memid)) over (order by joindate) AS count, firstname, surname
FROM cd.members
GROUP BY firstname, surname, joindate
order by joindate;
------
select facid, sum(slots) as total
from cd.bookings
group by facid
order by sum(slots) desc
    limit 1;
-------

----String

-------
select concat(surname,', ',firstname)from cd.members;
-----
select memid, telephone from cd.members
where telephone like '%(%'
-----
select LEFT(surname, 1) as letter, count(*) as count from cd.members
group by letter
order by letter;
------