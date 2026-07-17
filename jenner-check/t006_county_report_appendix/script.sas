/* Adapted from "FL HJR1369 2024 Policy Analysis.sas", Section IV: Appendices -- the
   Appendix E "County Homeowner Statistics" PROC REPORT, kept with the same column set,
   labels, and styled title (Times New Roman header/column styles, boxed rules, an
   ODS ESCAPECHAR-driven inline-style title). The source wrote this to a Windows PDF path
   via ODS PDF and read its input (mtr) from a chain of Excel imports and merges; this
   bundle keeps the PROC REPORT step itself unchanged and substitutes a small inline
   mock of mtr with the same six columns the source's Appendix E prints (b=county,
   e=estimated homeowners, f=total homestead exemptions, g=estimated senior homeowners,
   p=senior homeowner ratio, h=adjusted exemption take-up rate), and drops the ODS PDF
   destination in favor of the default listing so the report renders in this environment. */

data mtr;
	length b $20;
	input b $ e f g p h;
	datalines;
Alachua 108000 42000 31000 0.29 0.87
Baker 6200 2100 1900 0.31 0.91
Bay 78500 29800 24100 0.31 0.89
;
run;

ods escapechar='^';
title "^S={font_face='Times New Roman' font_size=14pt font_weight=bold font_style=roman color=black}
Appendix E: County Homeowner Statistics";
proc report data=mtr style(header)=[just=left font_face='Times New Roman']
	style(column)=[font_face='Times New Roman']
	style(report)=[bordercolor=black borderwidth=1px rules=all frame=box];
columns b e f g p h;
define b /"County";
define e /"Estimated Homeowners";
define f /"Total Homestead Exemptions";
define g /"Estimated Homeowners 64y.o.<";
define p /"Sr. Homeowner Ratio";
define h /"Adjusted Exemption Take-Up Rate";
run;
title;
