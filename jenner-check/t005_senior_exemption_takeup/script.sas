/* Adapted from "FL HJR1369 2024 Policy Analysis.sas", Section II: Primary Analytical
   Framework -- the %tu macro, which estimates each county's take-up rate for the current
   homestead exemption by cross-joining a census-derived senior-homeowner count table
   (census) against a per-county count of exempted parcels (from the FDOR tax roll), then
   symmetrically rescaling the resulting ratio to a 92% statewide average per Ihlanfeldt &
   Rodgers (2022) -- kept exactly as the source's (.92/.8742) scaling constant. The source
   loops FDOR county codes 11-77 reading taxco._&co via libname and an imported Census
   Bureau ACS table (census); this bundle substitutes a small inline census estimate table
   and two small inline county parcel extracts (taxco11/taxco12) with the same exmpt_01
   column the source counts on, so the cross-join, the count subquery, and the take-up
   scaling formula run unchanged over a 2-county %do loop. */

data census;
	input co_no total;
	datalines;
11 42000
12 15500
;
run;

/* Mock parcel-level records: co_no, exmpt_01 (nonzero/nonmissing = homestead-exempt) */
data taxco11;
	input co_no exmpt_01;
	datalines;
11 25000
11 25000
11 .
11 25000
11 0
11 25000
11 25000
;
run;
data taxco12;
	input co_no exmpt_01;
	datalines;
12 25000
12 .
12 25000
12 25000
;
run;

/*Acquiring county take-up rates for current homestead exemption -- same cross-join and
  92%-average rescale as the source's %tu macro*/

%macro tu;
proc sql;
%do co=11 %to 12;
create table tu&co as select
/*	This line symmetrically scales the take-up distribution to a 92% average to reflect increased*/
/*	take-up from a new and large policy, per Ihlanfeldt & Rodgers, 2022. Counties with a below-real*/
/*  population estimate will result in take-up rates over 100%*/
	n.*, e.e as exmpt format=comma12., (e.e/n.total)*(.92/.8742) as tu
	from census n,
		(select count(*) as e from taxco&co
			where exmpt_01 is not null
				and exmpt_01 ne 0) e
	where n.co_no=&co;
%end;
quit;
data tu;
set
	%do co=11 %to 12;
	tu&co %end;;
run;
%mend;
%tu;

proc print data=tu noobs;
	var co_no total exmpt tu;
run;
