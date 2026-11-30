# Introduction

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



###### SQL Queries
```sql
INSERT INTO facilities (facid, name, membercost, guestcost, initialoutlay, monthlymaintenance)
VALUES (9, 'Spa', 20, 30, 1000000, 800);
```
```sql
INSERT INTO facilities (facid, name, membercost, guestcost, initialoutlay, monthlymaintenance)
SELECT COALESCE(MAX(facid), -1) + 1, 'Spa', 20, 30, 1000000, 800
FROM facilities;
```

```sql
Update facilities set initialoutlay = 10000 where facid =1
```

###### Question 2: Lorem ipsum...



