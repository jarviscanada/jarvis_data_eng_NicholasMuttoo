# Club Membership & Facilities Database

## Introduction

This project aims to create a simple database for a club that tracks members, bookings and facilities. The database is built in PostgreSQL and all tables and queries were made through the PostgreSQL CLI. The project was built using Git and the GitFlow methodology. The users of this database want to store their membership data and bookings in a centralized database so they can run their club more efficiently. The members are stored in their own table and relate to other members through the recommended by field as well as bookings where they are in a one to many relationship. A booking relates to the member that booked it and the facility they booked.



## SQL Queries

### Table Setup (DDL)

```sql
CREATE SCHEMA IF NOT EXISTS cd;

CREATE TABLE cd.members (
    memid integer NOT NULL,
    surname character varying(200) NOT NULL,
    firstname character varying(200) NOT NULL,
    address character varying(300) NOT NULL,
    zipcode integer NOT NULL,
    telephone character varying(20) NOT NULL,
    recommendedby integer,
    joindate timestamp NOT NULL,
    CONSTRAINT members_pk PRIMARY KEY (memid),
    CONSTRAINT fk_members_recommendedby FOREIGN KEY (recommendedby)
        REFERENCES cd.members(memid) ON DELETE SET NULL
);

CREATE TABLE cd.facilities (
    facid integer NOT NULL,
    name character varying(100) NOT NULL,
    membercost numeric NOT NULL,
    guestcost numeric NOT NULL,
    initialoutlay numeric NOT NULL,
    monthlymaintenance numeric NOT NULL,
    CONSTRAINT facilities_pk PRIMARY KEY (facid)
);

CREATE TABLE cd.bookings (
    bookid integer NOT NULL,
    facid integer NOT NULL,
    memid integer NOT NULL,
    starttime timestamp NOT NULL,
    slots integer NOT NULL,
    CONSTRAINT bookings_pk PRIMARY KEY (bookid),
    CONSTRAINT fk_bookings_facid FOREIGN KEY (facid)
        REFERENCES cd.facilities(facid),
    CONSTRAINT fk_bookings_memid FOREIGN KEY (memid)
        REFERENCES cd.members(memid)
);
```

---

### Modifying Data

**Question 1: Insert some data into a table**
```sql
INSERT INTO cd.facilities (facid, name, membercost, guestcost, initialoutlay, monthlymaintenance)
VALUES (9, 'Spa', 20, 30, 1000000, 800);
```

**Question 2: Insert calculated data into a table**
```sql
INSERT INTO cd.facilities (facid, name, membercost, guestcost, initialoutlay, monthlymaintenance)
SELECT COALESCE(MAX(facid), -1) + 1, 'Spa', 20, 30, 1000000, 800
FROM cd.facilities;
```

**Question 3: Update some existing data**
```sql
UPDATE cd.facilities
SET initialoutlay = 10000
WHERE facid = 1;
```

**Question 4: Update a row based on the contents of another row**
```sql
UPDATE cd.facilities
SET
    guestcost = (SELECT guestcost FROM cd.facilities WHERE facid = 0) * 1.1,
    membercost = (SELECT membercost FROM cd.facilities WHERE facid = 0) * 1.1
WHERE facid = 1;
```

**Question 5: Delete all bookings**
```sql
DELETE FROM cd.bookings;
```

**Question 6: Delete a member from the `cd.members` table**
```sql
DELETE FROM cd.members
WHERE memid = 37;
```

---

### Basics

**Question 1: Control which rows are retrieved - part 2**
```sql
SELECT facid, name, membercost, monthlymaintenance
FROM cd.facilities
WHERE membercost != 0
  AND membercost < monthlymaintenance / 50;
```

**Question 2: Basic string searches**
```sql
SELECT *
FROM cd.facilities
WHERE name LIKE '%Tennis%';
```

**Question 3: Matching against multiple possible values**
```sql
SELECT *
FROM cd.facilities
WHERE facid IN (1, 5);
```

**Question 4: Working with dates**
```sql
SELECT memid, surname, firstname, joindate
FROM cd.members
WHERE joindate >= '2012-09-01 00:00:00';
```

**Question 5: Combining results from multiple queries**
```sql
SELECT surname
FROM cd.members
UNION
SELECT name
FROM cd.facilities;
```

---

### Joins

**Question 1: Retrieve the start times of members' bookings**
```sql
SELECT b.starttime
FROM cd.bookings AS b
INNER JOIN cd.members AS m
    ON m.memid = b.memid
WHERE m.firstname = 'David'
  AND m.surname = 'Farrell';
```

**Question 2: Work out the start times of bookings for tennis courts**
```sql
SELECT b.starttime AS start, f.name
FROM cd.facilities AS f
INNER JOIN cd.bookings AS b
    ON b.facid = f.facid
WHERE b.starttime >= '2012-09-21'
  AND b.starttime < '2012-09-22'
  AND f.name LIKE '%Tennis %'
ORDER BY b.starttime;
```

**Question 3: Produce a list of all members, along with their recommender**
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

**Question 4: Produce a list of all members who have recommended another member**
```sql
SELECT DISTINCT
    recs.firstname,
    recs.surname
FROM cd.members AS mems
INNER JOIN cd.members AS recs
    ON mems.recommendedby = recs.memid
ORDER BY recs.surname, recs.firstname;
```

---

### Aggregation

**Question 1: Count the number of recommendations each member makes**
```sql
SELECT recommendedby, COUNT(*) AS count
FROM cd.members
WHERE recommendedby IS NOT NULL
GROUP BY recommendedby
ORDER BY recommendedby;
```

**Question 2: List the total slots booked per facility**
```sql
SELECT facid, SUM(slots) AS count
FROM cd.bookings
GROUP BY facid
ORDER BY facid;
```

**Question 3: List the total slots booked per facility in a given month**
```sql
SELECT facid, SUM(slots) AS count
FROM cd.bookings
WHERE starttime >= '2012-09-01'
  AND starttime < '2012-10-01'
GROUP BY facid
ORDER BY count;
```

**Question 4: List the total slots booked per facility per month**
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

**Question 5: Find the count of members who have made at least one booking**
```sql
SELECT COUNT(DISTINCT memid) AS count
FROM cd.bookings;
```

**Question 6: List each member's first booking after September 1st, 2012**
```sql
SELECT
    m.surname,
    m.firstname,
    m.memid,
    MIN(b.starttime) AS starttime
FROM cd.bookings AS b
INNER JOIN cd.members AS m
    ON m.memid = b.memid
WHERE b.starttime >= '2012-09-01'
GROUP BY m.surname, m.firstname, m.memid
ORDER BY m.memid;
```

**Question 7: Produce a list of member names, with each row containing the total member count**
```sql
SELECT
    COUNT(*) OVER () AS count,
    firstname,
    surname
FROM cd.members
ORDER BY joindate;
```

**Question 8: Produce a numbered list of members**
```sql
SELECT
    ROW_NUMBER() OVER (ORDER BY joindate) AS count,
    firstname,
    surname
FROM cd.members
ORDER BY joindate;
```

**Question 9: Output the facility id that has the highest number of slots booked, again**
```sql
WITH facility_totals AS (
    SELECT
        facid,
        SUM(slots) AS total,
        RANK() OVER (ORDER BY SUM(slots) DESC) AS rank
    FROM cd.bookings
    GROUP BY facid
)
SELECT facid, total
FROM facility_totals
WHERE rank = 1;
```

---

### Strings

**Question 1: Format the names of members**
```sql
SELECT CONCAT(surname, ', ', firstname) AS name
FROM cd.members;
```

**Question 2: Find telephone numbers with parentheses**
```sql
SELECT memid, telephone
FROM cd.members
WHERE telephone LIKE '%(%';
```

**Question 3: Count the number of members whose surname starts with each letter of the alphabet**
```sql
SELECT
    LEFT(surname, 1) AS letter,
    COUNT(*) AS count
FROM cd.members
GROUP BY letter
ORDER BY letter;
```
