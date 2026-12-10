# Introduction
This project aims to create a simple database for a club that tracks members, bookings and facilities. The database is built in PostgreSQL and all tables and queries were made through the PostgreSQL CLI. The project was built using Git and the GitFlow methodology. The users of this database want to store their membership data and bookings in a centralized database so they can run their club more efficiently. The members are stored in their own table and relate to other members through the recommended by field as well as bookings where they are in a one to many relationship. A booking relates to the member that booked it and the facility they booked.
# SQL Queries

###### Table Setup (DDL)
```sql 
CREATE TABLE members (
                         memid integer NOT NULL,
                         surname character varying(200) NOT NULL,
                         firstname character varying(200) NOT NULL,
                         address character varying(300) NOT NULL,
                         zipcode integer NOT NULL,
                         telephone character varying(20) NOT NULL,
                         recommendedby integer,
                         joindate timestamp NOT NULL,
                         CONSTRAINT members_pk PRIMARY KEY (memid),
                         CONSTRAINT fk_members_recommendedby FOREIGN KEY (recommendedby) REFERENCES members(memid) ON DELETE SET NULL
);

CREATE TABLE facilities (
                            facid integer NOT NULL,
                            name character varying(100) NOT NULL,
                            membercost numeric NOT NULL,
                            guestcost numeric NOT NULL,
                            initialoutlay numeric NOT NULL,
                            monthlymaintenance numeric NOT NULL,
                            CONSTRAINT facilities_pk PRIMARY KEY (facid)
);

CREATE TABLE bookings (
                          bookid integer NOT NULL,
                          facid integer NOT NULL,
                          memid integer NOT NULL,
                          starttime timestamp NOT NULL,
                          slots integer NOT NULL,
                          CONSTRAINT bookings_pk PRIMARY KEY (bookid),
                          CONSTRAINT fk_bookings_facid FOREIGN KEY (facid) REFERENCES facilities(facid),
                          CONSTRAINT fk_bookings_memid FOREIGN KEY (memid) REFERENCES members(memid)
);

```




###### Modifying Data
Question 1: Insert some data into a table
```sql
INSERT INTO facilities (facid, name, membercost, guestcost, initialoutlay, monthlymaintenance)
VALUES (9, 'Spa', 20, 30, 1000000, 800);
```
Question 2: Insert calculated data into a table
```sql
INSERT INTO facilities (facid, name, membercost, guestcost, initialoutlay, monthlymaintenance)
SELECT COALESCE(MAX(facid), -1) + 1, 'Spa', 20, 30, 1000000, 800
FROM facilities;
```
Question 3: Update some existing data
```sql
Update facilities set initialoutlay = 10000 where facid =1
```
Question 4: Update a row based on the contents of another row
```sql
UPDATE facilities
SET guestcost = (SELECT guestcost FROM facilities WHERE facid = 0) * 1.1,
    membercost = (SELECT membercost FROM facilities WHERE facid = 0) * 1.1
WHERE facid = 1
```
Question 5: Delete all bookings
```sql
delete from cd.bookings
```
Question 6: Delete a member from the cd.members table
```sql
delete from cd.members where memid = 37
```
###### Basics
Question 1: Control which rows are retrieved - part 2
```sql
SELECT facid, name, membercost, monthlymaintenance
FROM cd.facilities
WHERE membercost != 0 and membercost < monthlymaintenance/50;
```
Question 2: Basic string searches
```sql
Select * from cd.facilities where name like '%Tennis%'
```
Question 3: Matching against multiple possible values
```sql
select * from cd.facilities where facid =1 or facid = 5
```
Question 4: Working with dates
```sql
SELECT memid, surname, firstname, joindate
FROM cd.members
WHERE joindate > '2012-09-01 00:00:00';
```
Question 5: Combining results from multiple queries
```sql
SELECT surname FROM cd.members
UNION
SELECT name FROM cd.facilities;
```

###### Joins
Question 1: Retrieve the start times of members' bookings
```sql
SELECT starttime from cd.bookings
INNER JOIN cd.members on cd.members.memid=cd.bookings.memid
where cd.members.firstname = 'David' and cd.members.surname = 'Farrell';
```
Question 2: Work out the start times of bookings for tennis courts
```sql
SELECT starttime as start, name from cd.facilities
                                         INNER JOIN cd.bookings on cd.bookings.facid = cd.facilities.facid
where cd.bookings.starttime >= '2012-09-21' and cd.bookings.starttime<'2012-09-22'
  and cd.facilities.name LIKE '%Tennis %'
order by starttime;
```
Question 3: Produce a list of all members, along with their recommender
```sql
SELECT
    mems.firstname AS memfname,
    mems.surname AS memsurname,
    recs.firstname AS recfname,
    recs.surname AS recsname
FROM cd.members AS mems
         LEFT OUTER JOIN cd.members AS recs
                         ON mems.recommendedby = recs.memid
ORDER BY memsurname, memfname;
```
Question 4: Produce a list of all members who have recommended another member
```sql
select distinct recs.firstname, recs.surname from cd.members as mems
left outer join cd.members as recs on mems.recommendedby = recs.memid
where recs.memid is not null
order by recs.surname;
```
###### Aggregation
Question 1: Count the number of recommendations each member makes.
```sql
select recommendedby, count(*) as count from cd.members
where recommendedby is not null

group by recommendedby
order by recommendedby;
```
Question 2: List the total slots booked per facility
```sql
select facid, sum(slots) as count from cd.bookings

group by facid
order by facid;
```
Question 3: List the total slots booked per facility in a given month
```sql
select facid, sum(slots) as count from cd.bookings
WHERE starttime >= '2012-09-01'
  AND starttime < '2012-10-01'

group by facid
order by count;
```
Question 4: List the total slots booked per facility per month
```sql
SELECT
    facid,
    EXTRACT(MONTH FROM starttime) AS month,
    SUM(slots) AS "Total Slots"
FROM cd.bookings
WHERE starttime >= '2012-01-01'
  AND starttime < '2013-01-01'
GROUP BY facid, month
ORDER BY facid, month;
```
Question 5: Find the count of members who have made at least one booking
```sql
select  count(distinct memid) as count from cd.bookings
;
```
Question 6: List each member's first booking after September 1st 2012
```sql
select cd.members.surname, cd.members.firstname, cd.members.memid, min(cd.bookings.starttime) as starttime from cd.bookings
                                                                                                                    inner join cd.members on cd.members.memid = cd.bookings.memid
where cd.bookings.starttime > '2012-09-01'
group by cd.members.surname,
         cd.members.firstname,
         cd.members.memid
order by cd.members.memid;
```
Question 7: Produce a list of member names, with each row containing the total member count
```sql
SELECT (select count(*) from cd.members) AS count, firstname, surname
FROM cd.members
GROUP BY firstname, surname, joindate
order by joindate;
```
Question 8: Produce a numbered list of members
```sql
SELECT sum(count(memid)) over (order by joindate) AS count, firstname, surname
FROM cd.members
GROUP BY firstname, surname, joindate
order by joindate;
```
Question 9: Output the facility id that has the highest number of slots booked, again
```sql
select facid, sum(slots) as total
from cd.bookings
group by facid
order by sum(slots) desc
    limit 1;
```
###### Strings
Question 1: Format the names of members
```sql
select concat(surname,', ',firstname)from cd.members;
```
Question 2: Find telephone numbers with parentheses
```sql
select memid, telephone from cd.members
where telephone like '%(%'
```
Question 3: Count the number of members whose surname starts with each letter of the alphabet
```sql
select LEFT(surname, 1) as letter, count(*) as count from cd.members
group by letter
order by letter;
```