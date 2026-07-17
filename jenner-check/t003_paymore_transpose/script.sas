/* Adapted from "FL HJR1369 2024 Policy Analysis.sas", Section IV: Appendices -- the
   %paymore macro (counts homeowners whose tax levy under a hybrid millrate+surtax
   replacement exceeds their current levy) followed by the hybrid/PROC TRANSPOSE block that
   pivots each county's "share of homeowners paying more" into one wide row keyed by county
   name (matching the source's hybridtx/millonlytx output shape). The source loops FDOR
   county codes 11-77 reading taxco._&co parcel extracts joined against a county rate table
   (mt, itself built from imported Excel master tables); this bundle substitutes two small
   inline parcel tables (taxco11/taxco12) and a matching two-row rate table (mt) with the
   same columns (a=county code, b=county name, ac/ad=pre-policy millrates, ag/ah=post-policy
   millrates) so the macro, the ratio calc, and the PROC TRANSPOSE step run unchanged. */

data mt;
	input a b $ ac ad ag ah;
	datalines;
11 Alachua 0.0072 0.0061 0.0058 0.0049
12 Baker 0.0081 0.0069 0.0064 0.0055
;
run;

/* Mock parcel-level records shaped like the FDOR extract: co_no, dor_uc (use-code,
   1-2/4-5/8-9 = residential classes the source filters to), tv_nsd, tv_sd */
data taxco11;
	input co_no dor_uc tv_nsd tv_sd;
	datalines;
11 1 185000 190000
11 1 260000 265000
11 4 95000 98000
11 8 410000 415000
11 2 60000 62000
;
run;
data taxco12;
	input co_no dor_uc tv_nsd tv_sd;
	datalines;
12 1 220000 225000
12 4 130000 132000
12 8 340000 345000
12 1 70000 72000
;
run;

/* Denominator: count of residential parcels per county (mirrors the source's n2&co) */
%macro n2;
proc sql;
%do co=11 %to 12;
create table n2_&co as select count(*) as n from taxco&co where
	(dor_uc between 1 and 2) or (dor_uc between 4 and 5) or (dor_uc between 8 and 9);
%end;
quit;
data n2;
set %do co=11 %to 12; n2_&co %end;;
run;
%mend;
%n2;

/* Numerator: count of residential parcels whose hybrid post-policy levy exceeds today's
   levy (kept exactly as the source's WHERE newlevy>levy filter on scalar levy/newlevy) */
%macro paymore;
proc sql;
%do co=11 %to 12;
create table pm&co as
select count(*) as more from
(select sum(c.tv_nsd*mt.ac,c.tv_sd*mt.ad) as levy,
sum(sum(c.tv_nsd,-100000)*mt.ag,sum(c.tv_sd,-100000)*mt.ah) as newlevy
from taxco&co c
inner join mt on mt.a=c.co_no
where
(c.dor_uc between 1 and 2) or (c.dor_uc between 4 and 5) or (c.dor_uc between 8 and 9))
where newlevy>levy;
%end;
quit;
data pm;
set %do co=11 %to 12; pm&co %end;;
run;
%mend;
%paymore;

data hybrid;
merge pm n2;
paymore_h=more/n;
run;

data hybrid(keep=b paymore_h rename=(paymore_h=pct_paymore_hybrid));
merge mt hybrid;
format paymore_h percent6.;
run;

proc transpose data=hybrid out=hybridtx name=b;
id b;
var pct_paymore_hybrid;
run;

data hybridtx;
set hybridtx;
drop b;
run;

proc print data=hybridtx noobs;
run;
