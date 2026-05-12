create database ontapss15;
use ontapss15;

create table students(
	student_id varchar(5) primary key,
	full_name varchar(50) not null,
	total_debt decimal(10,2) default 0
);

create table subjects(
	subject_id varchar(5) primary key,
	subject_name varchar(50) not null,
	credits int check (credits > 0)
);

create table grades(
	student_id varchar(5),
    foreign key(student_id)references students(student_id),
	subject_id varchar(5),
    foreign key(subject_id) references subjects(subject_id),
	score decimal(4,2) check(score between 0 and 10)
);

create table grade_log(
	log_id int primary key auto_increment,
	student_id varchar(5),
    foreign key(student_id)references students(student_id),
	old_score decimal(4,2),
	new_score decimal(4,2),
	change_date datetime default current_timestamp
);

insert into students(student_id, full_name, total_debt) values
('SV01', 'Nguyen Van A', 1000000.00),
('SV03', 'Tran Thi B', 6000000.00),
('SV04', 'Le Van C', 2000000.00);

insert into subjects(subject_id, subject_name, credits) values
('M001', 'Mathematics', 3),
('P001', 'Physics', 4),
('C001', 'Chemistry', 3),
('E001', 'English', 2);

insert into grades(student_id, subject_id, score) values
('SV01', 'M001', 8.50),
('SV01', 'P001', 7.20),
('SV03', 'M001', 6.00),
('SV03', 'C001', 10.00),
('SV04', 'E001', 3.50);

insert into grade_log(student_id, old_score, new_score) values
('SV01', 7.00, 8.50),
('SV03', 5.50, 6.00),
('SV04', 4.00, 5.50);
-- cau 1
delimiter //
create trigger tg_check_score
before insert on grades
for each row
begin
    if NEW.score < 0 then
        set NEW.score = 0;
    elseif NEW.score > 10 then
        set NEW.score = 10;
    end if;
end;
//
delimiter ;

-- cau 2
delimiter //
start transaction;
insert into students(student_id, full_name)
values ('SV02', 'Ha Bich Ngoc');
update students
set total_debt = 5000000 where student_id = 'SV02';
commit;
//
delimiter ;

-- cau 3
delimiter //
create trigger tg_log_grade_update
after update on grades
for each row
begin
    insert into grade_log(student_id, old_score, new_score, change_date)
    values (OLD.student_id, OLD.score, NEW.score, now());
end;
//
delimiter ;

-- cau 4
delimiter //
create procedure sp_pay_tuition(out sp_thongbaotien varchar(100))
begin
    declare current_debt decimal(10,2);
    start transaction;
    select total_debt into current_debt
    from students
    where student_id = 'SV01';
    update students
    set total_debt = total_debt - 2000000.00
    where student_id = 'SV01';
	select total_debt into current_debt
    from students
    where student_id = 'SV01';
    if current_debt < 0 then
        set sp_thongbaotien = 'huybo';
        rollback;
    else
        set sp_thongbaotien = 'thanhcong';
        commit;
    end if;
end;
//
delimiter ;
set @sp_thongbaotien = '';
call sp_pay_tuition(@sp_thongbaotien);
select @sp_thongbaotien;


