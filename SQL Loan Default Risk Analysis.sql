drop table if exists loan_default
create table loan_default(
	LoanID text primary key,
	Age int,
	Income varchar(20),
	LoanAmount bigint,
	CreditScore int,
	MonthsEmployed int,
	NumCreditLines int,
	InterestRate float,
	LoanTerm int,
	DTIRatio float,
	Education varchar(20),
	EmploymentType varchar(20),
	MaritalStatus varchar(20),
	HasMortgage varchar(10),
	HasDependents varchar(10),
	LoanPurpose varchar(20),
	HasCoSigner varchar(10),
	Default_loan int
)

-- change data type
ALTER TABLE loan_default
ALTER COLUMN Income TYPE INT USING Income::INT;



select * from loan_default


-- 1      Total loans and total loan amount    	COUNT, SUM

select sum(loanamount) as Total_Amount from loan_default

select count(loanid) as Total_loanid from loan_default

-- 2	Overall default percentage	CASE, AVG

select 
	cast(cast(sum(Default_loan)*100 as decimal(10,2))
	/
	cast((select count(Default_loan) from loan_default) as decimal(10,2)) as decimal(10,2)) 
from loan_default



-- 3	Top 5 risky loan purposes	GROUP BY, ORDER BY

select LoanPurpose, sum(Default_loan) as Default_loan_sum
from loan_default
group by 1
order by Default_loan_sum desc limit 5





-- 4	Default rate by employment type	GROUP BY


select EmploymentType, sum(Default_loan) as Default_loan_sum
from loan_default
group by 1




-- 5	Average loan amount by education	AVG

select Education, cast(avg(loanamount) as decimal(10,2)) as avg_loanamount
from loan_default
group by 1





-- 6	Customers with income below 30,000 and default = 1	WHERE

select loanid from loan_default
where Income < 30000 and Default_loan = 1;



-- 7	Loan categories with default rate above 12%	HAVING



select LoanPurpose, sum(Default_loan) as total_Default_loan,
 cast(cast((sum(Default_loan)*100) as decimal(10,2))/cast(count(Default_loan) as decimal(10,2)) as decimal(10,2))
from loan_default
group by 1
having cast(cast((sum(Default_loan)*100) as decimal(10,2))/cast(count(Default_loan) as decimal(10,2)) as decimal(10,2)) > 12





-- 8	Rank loan purposes by default rate	DENSE_RANK


select LoanPurpose, sum(Default_loan) as Default_loan,
	Dense_rank() over (order by sum(Default_loan) desc) as Ranks
from loan_default
group by 1




-- 9	Compare default rate across credit score groups	CASE WHEN


select
	case
		when CreditScore >= 300 and CreditScore < 400 then '300-400'
		when CreditScore >= 400 and CreditScore < 500 then '400-500'
		when CreditScore >= 500 and CreditScore < 600 then '500-600'
		when CreditScore >= 600 and CreditScore < 700 then '600-700'
		when CreditScore >= 700 and CreditScore < 800 then '700-800'
		when CreditScore >= 800 and CreditScore < 850 then '800-850'
		end as CreditScore_Group,
		sum(Default_loan) as Default_loan
	
from loan_default
group by CreditScore_Group
order by Default_loan desc



-- Find customers whose loan amount is higher than the average loan amount.

select loanid 
from loan_default
where loanamount > (select avg(loanamount) from loan_default)














