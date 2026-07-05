-- =========================================================================
-- SYSTEM: Football Ticket Booking System Database Setup Template
-- DESCRIPTION: Pseudo-DDL Template for Table Creation & Data Insertion
-- INSTRUCTIONS: Replace 'TYPE' and the constraint placeholders with your own
--               actual data types, relational keys, and check criteria.
-- =========================================================================
create database assignment
-- DROP TABLES IF THEY ALREADY EXIST TO PREVENT CONFLICTS
DROP TABLE IF EXISTS Bookings;

DROP TABLE IF EXISTS Matches;

DROP TABLE IF EXISTS Users;

-- =========================================================================
-- 1. CREATE USERS TABLE
-- =========================================================================
create table users (
  user_id serial,
  full_name varchar(100) not null,
  email varchar(100) not null,
  role varchar(20) not null,
  phone_number varchar(15),
  primary key (user_id),
  unique (email),
  check (role in ('Ticket Manager', 'Football Fan'))
);

-- =========================================================================
-- 2. CREATE MATCHES TABLE
-- =========================================================================
create table matches (
  match_id serial,
  fixture varchar(100) not null,
  tournament_category varchar(100) not null,
  base_ticket_price decimal(10, 2) not null,
  match_status varchar(20) not null,
  primary key (match_id),
  check (base_ticket_price >= 0),
  check (
    match_status in (
      'Available',
      'Selling Fast',
      'Sold Out',
      'Postponed'
    )
  )
);

-- =========================================================================
-- 3. CREATE BOOKINGS TABLE
-- =========================================================================
create table bookings (
  booking_id serial,
  user_id int not null,
  match_id int not null,
  seat_number varchar(10),
  payment_status varchar(20),
  total_cost decimal(10, 2) not null,
  primary key (booking_id),
  foreign key (user_id) references users (user_id),
  foreign key (match_id) references matches (match_id),
  check (total_cost >= 0),
  check (
    payment_status in ('Pending', 'Confirmed', 'Cancelled', 'Refunded')
  )
);

-- =========================================================================
-- DATA SEEDING: INSERT SAMPLE DATA INTO USERS
-- =========================================================================
INSERT INTO
  Users (user_id, full_name, email, role, phone_number)
VALUES
  (
    1,
    'Tanvir Rahman',
    'tanvir@mail.com',
    'Football Fan',
    '+8801711111111'
  ),
  (
    2,
    'Asif Haque',
    'asif@mail.com',
    'Football Fan',
    '+8801722222222'
  ),
  (
    3,
    'Sajjad Rahman',
    'sajjad@mail.com',
    'Ticket Manager',
    '+8801733333333'
  ),
  (
    4,
    'Jannat Ara',
    'jannat@mail.com',
    'Football Fan',
    NULL
  );

-- =========================================================================
-- DATA SEEDING: INSERT SAMPLE DATA INTO MATCHES
-- =========================================================================
INSERT INTO
  Matches (
    match_id,
    fixture,
    tournament_category,
    base_ticket_price,
    match_status
  )
VALUES
  (
    101,
    'Real Madrid vs Barcelona',
    'Champions League',
    150.00,
    'Available'
  ),
  (
    102,
    'Man City vs Liverpool',
    'Premier League',
    120.00,
    'Selling Fast'
  ),
  (
    103,
    'Bayern Munich vs PSG',
    'Champions League',
    130.00,
    'Available'
  ),
  (
    104,
    'AC Milan vs Inter Milan',
    'Serie A',
    90.00,
    'Sold Out'
  ),
  (
    105,
    'Juventus vs Roma',
    'Serie A',
    80.00,
    'Available'
  );

-- =========================================================================
-- DATA SEEDING: INSERT SAMPLE DATA INTO BOOKINGS
-- =========================================================================
INSERT INTO
  Bookings (
    booking_id,
    user_id,
    match_id,
    seat_number,
    payment_status,
    total_cost
  )
VALUES
  (501, 1, 101, 'A-12', 'Confirmed', 150.00),
  (502, 1, 102, 'B-04', 'Confirmed', 120.00),
  (503, 2, 101, 'A-13', 'Confirmed', 150.00),
  (504, 2, 101, NULL, NULL, 150.00),
  (505, 3, 102, 'C-20', 'Pending', 120.00);

-- =========================================================================
--QUERY-1
-- =========================================================================

select
  match_id,
  fixture,
  base_ticket_price
from
  matches
where
  tournament_category ilike ('Champions League')
  and match_status ilike ('available')
  
-- =========================================================================
--QUERY-2
-- =========================================================================
select
  user_id,
  full_name,
  email
from
  users
where
  full_name ilike 'tanvir%'
  or full_name ilike '%haque%'
  
-- =========================================================================
--QUERY-3
-- =========================================================================
select
  booking_id,
  user_id,
  match_id,
  coalesce(payment_status, 'Action Required') as systematic_status
from
  bookings
where
  payment_status is null
  
-- =========================================================================
--QUERY-4
-- =========================================================================
select
  b.booking_id,
  u.full_name,
  m.fixture,
  b.total_cost
from
  bookings b
  inner join users u on b.user_id = u.user_id
  inner join matches m on b.match_id = m.match_id;

-- =========================================================================
--QUERY-5
-- =========================================================================
select
  u.user_id,
  u.full_name,
  b.booking_id
from
  users u
  left join bookings b on u.user_id = b.user_id
  left join matches m on b.match_id = m.match_id;

-- =========================================================================
--QUERY-6
-- =========================================================================
select
  b.booking_id,
  m.match_id,
  b.total_cost
from
  bookings b
  left join matches m on b.match_id = m.match_id
where
  b.total_cost > (
    select
      avg(total_cost)
    from
      bookings
  )
 -- =========================================================================
--QUERY-7
-- =========================================================================

select
    match_id,
    fixture,
    base_ticket_price
from matches
order by base_ticket_price desc
limit 2 offset 1;