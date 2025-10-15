create database finalproject;
use finalproject;

create table departments(
  departmentid int primary key,
  departmentname varchar(100)
);

create table instructors(
  instructorid int primary key,
  firstname varchar(50),
  lastname varchar(50),
  email varchar(50),
  salary decimal(10,2),
  departmentid int
);

create table courses(
  courseid int primary key,
  coursename varchar(100),
  credits int,
  departmentid int
);

create table students(
  studentid int primary key,
  firstname varchar(50),
  lastname varchar(50),
  email varchar(50),
  birthdate date,
  enrollmentdate date
);

create table enrollments(
  enrollmentid int primary key,
  studentid int,
  courseid int
);

alter table instructors
add constraint instructor_department
foreign key (departmentid) references departments(departmentid);

alter table courses
add constraint course_department
foreign key (departmentid) references departments(departmentid);

alter table enrollments
add constraint enrollment_student
foreign key (studentid) references students(studentid),
add constraint enrollment_course
foreign key (courseid) references courses(courseid);

insert into departments(departmentid,departmentname)
values(10,'Engineering'),
(20,'Arts');

insert into instructors(instructorid,firstname,lastname,email,salary,departmentid)
values(101,'Emily','Carter','emily.carter@univ.edu',85000,10),
(102,'David','Chen','david.chen@univ.edu',72000,20);

insert into courses(courseid,coursename,credits,departmentid)
values(301,'Data Science',4,10),
(302,'Algorithms',4,10),
(303,'SQL',3,20),
(304,'Modern History',3,20),
(305,'Calculus I',5,10);

insert into students(studentid,firstname,lastname,email,birthdate,enrollmentdate)
values(1001,'Sophia','Miller','sophia.m@gmail.com','2003-05-10','2020-08-25'),
(1002,'Ethan','Wilson','ethan.w@gmail.com','2005-02-14','2023-01-15'),
(1003,'Chloe','Adams','chloe.a@gmail.com','2004-11-20','2021-09-01'),
(1004,'Liam','Baker','liam.b@gmail.com','2006-07-30','2024-03-01'),
(1005,'Olivia','Perez','olivia.p@gmail.com','2005-01-01','2022-07-01');

insert into enrollments(enrollmentid,studentid,courseid)
values(100,1001,301),
(101,1001,302),
(102,1002,302),
(103,1003,302),
(104,1003,304),
(105,1004,304),
(106,1005,301),
(107,1005,302),
(108,1005,303),
(109,1004,302);

alter table enrollments
add column enrollmentdate date;

delete from enrollments;

insert into enrollments(enrollmentid,studentid,courseid,enrollmentdate)
values(100,1001,301,'2022-08-05'),
(101,1001,302,'2023-08-05'),
(102,1002,302,'2023-10-08'),
(103,1003,302,'2022-11-12'),
(104,1003,304,'2022-07-15'),
(105,1004,304,'2022-06-10'),
(106,1005,301,'2022-09-22'),
(107,1005,302,'2023-12-25'),
(108,1005,303,'2022-08-07'),
(109,1004,302,'2023-08-05');


-- Query 1 - CRUD for all tables

-- Students CRUD
insert into students(studentid,firstname,lastname,email,birthdate,enrollmentdate)
values (1006,'Sam','Jones','sam.jones@student.edu','2005-05-15','2024-05-15');

select * from students;

update students 
set lastname = 'Green' where studentid = 1006;

delete from students where studentid = 1006;

-- Course CRUD
insert into courses(courseid,coursename,credits,departmentid)
values(306,'Cyber Security',4,10);

select * from courses;

update courses
set credits = 3 where courseid= 306;

delete from courses where courseid = 306;

-- Departments CRUD
insert into departments(departmentid,departmentname)
values(30,'Science');

select * from departments;

update departments
set departmentname = 'Chemistry' where departmentid = 30;

delete from departments where departmentid = 30;

-- Instructors CRUD
insert into instructors(instructorid,firstname,lastname,email,salary,departmentid)
values(103,'Ryan','Scott','ryan.scott@univ.edu',78000,20);

select * from instructors;

update instructors
set departmentid = 10 where instructorid = 103;

delete from instructors where instructorid = 103;

insert into enrollments(enrollmentid,studentid,courseid,enrollmentdate)
values(110,1001,304,'2023-12-31');

select * from enrollments;

update enrollments
set courseid = 303 where enrollmentid = 110;

delete from enrollments where enrollmentid = 110;

select * from students where year(enrollmentdate) > 2022;

select * from courses c
join departments d on c.departmentid = d.departmentid
where d.departmentname = 'Arts'
limit 5;

select c.coursename, count(e.studentid) as total_students
from courses c
join enrollments e on c.courseid = e.courseid
group by c.coursename
having count(e.studentid) > 5;

select s.studentid, s.firstname, s.lastname
from students s
join enrollments e1 on s.studentid = e1.studentid
join enrollments e2 on s.studentid = e2.studentid
where e1.courseid = 301 and e2.courseid = 302;

select distinct s.studentid, s.firstname, s.lastname
from students s
join enrollments e on s.studentid = e.studentid
join courses c on e.courseid = c.courseid
where c.coursename in ('Data Science', 'SQL');

select avg(credits) as avg_credits from courses;

select max(i.salary) as max_salary
from instructors i
join departments d on i.departmentid = d.departmentid
where d.departmentname = 'Engineering';

select d.departmentname, count(distinct e.studentid) as total_students
from departments d
join courses c on d.departmentid = c.departmentid
join enrollments e on c.courseid = e.courseid
group by d.departmentname;

select s.firstname, s.lastname, c.coursename
from students s
inner join enrollments e on s.studentid = e.studentid
inner join courses c on e.courseid = c.courseid;

select s.firstname, s.lastname, c.coursename
from students s
left join enrollments e on s.studentid = e.studentid
left join courses c on e.courseid = c.courseid;

select s.studentid, s.firstname, s.lastname
from students s
where s.studentid in (select e.studentid from enrollments e
where e.courseid
in(select courseid from enrollments group by courseid having count(studentid) > 10));

select studentid, firstname, year(enrollmentdate) as enroll_year from students;

select concat(firstname, ' ', lastname) as instructor_name from instructors;

select e.courseid, c.coursename,count(e.studentid) as total_students,sum(count(e.studentid))
over(order by c.coursename) as running_total
from enrollments e
join courses c on e.courseid = c.courseid
group by e.courseid, c.coursename;

select firstname, lastname,
case
  when year(curdate()) - year(enrollmentdate) > 4 then 'senior'
  else 'junior'
end as status
from students;