/* Adapted from "FL HJR1369 2024 Policy Analysis.sas", Section II: Primary Analytical
   Framework -- the %revtotals macro that computes, per county, total property tax revenue
   from a joined parcel/millage-rate query. The source loops FDOR county codes 11-77 (67
   Florida counties) reading county-level parcel extracts from a libname (taxco._&co) joined
   against a millage-rate table (mill), with the exact %do co=11 %to 77; iterative-macro
   range the original uses. This bundle keeps that range-loop form (scaled to 3 counties,
   11-13) and the %revtotals join/aggregation logic unchanged, substituting small inline
   parcel samples (taxco11/taxco12/taxco13) and a matching mill table so the macro runs
   end-to-end without any external tax-roll files or Excel import. The revenue-loss step is
   completed here with a straightforward exemption-levy recompute in place of the source's
   %rlevy macro, keeping the same rloss = post-exemption levy - current revenue framing. */

data mill;
	input county millrate s_millrate;
	datalines;
11 0.0072 0.0061
12 0.0081 0.0069
13 0.0065 0.0058
;
run;

/* Mock parcel-level records shaped like the FDOR tax-roll extract: co_no, tv_nsd (taxable
   value non-school-district), tv_sd (taxable value school-district) */
data taxco11;
	input co_no tv_nsd tv_sd;
	datalines;
11 185000 190000
11 260000 265000
11 95000 98000
11 410000 415000
;
run;
data taxco12;
	input co_no tv_nsd tv_sd;
	datalines;
12 220000 225000
12 130000 132000
12 340000 345000
;
run;
data taxco13;
	input co_no tv_nsd tv_sd;
	datalines;
13 505000 510000
13 275000 280000
13 88000 90000
13 150000 155000
13 610000 615000
;
run;

/* Total property revenue by county */

%macro revtotals;
%do co=11 %to 13;
proc sql;
create table corev&co as select sum(nsd_sum,sd_sum) as corevsum from
	(select sum(r.tv_nsd*m.millrate) as nsd_sum, sum(r.tv_sd*m.s_millrate) as sd_sum
				from taxco&co r
				inner join mill m on m.county=r.co_no
				having sum(nsd_sum,sd_sum) gt 0);
%end;
quit;
data rev24co;
set %do co=11 %to 13; corev&co %end;;
run;
%mend;
%revtotals;

/* County totals under a real property exemption increase (each parcel's taxable value
   reduced by $100,000 before the millage rate is applied; negative post-exemption values
   floor to zero, same as the source's intent of not crediting a parcel below $0 taxable) */

%macro rlevy;
proc sql;
	%do co=11 %to 13;
		create table rtotal&co as select sum(nsd_levy,sd_levy) as rtotal from
			(select
			sum(max(r.tv_nsd-100000,0)*m.millrate) as nsd_levy,
			sum(max(r.tv_sd-100000,0)*m.s_millrate) as sd_levy
				from taxco&co r
				inner join mill m on m.county=r.co_no);
	%end;
quit;
data rlevyxlsx;
set %do co=11 %to 13; rtotal&co %end;;
run;
%mend;
%rlevy;

/* Merge and compute total loss, mirroring the source's rev_loss data step (no BY --
   mill/rlevyxlsx/rev24co are all built in the same county order, as in the original) */
data rev_loss;
merge mill rlevyxlsx rev24co;
run;

data rev_loss;
set rev_loss;
rloss=rtotal-corevsum;
format
rtotal comma16.
corevsum comma16.
rloss comma16.;
run;

proc print data=rev_loss noobs;
	var county corevsum rtotal rloss;
run;
