/* mock input standing in for the result of the indic.* left-join in the original script */
%let by_year=2015;
%let refdate=31dec2014;
data pop_0_14_at_year_indicators;
	array ch_total_da_onben_a[27] ch_total_da_onben_1988-ch_total_da_onben_2014;
	array child_not_a[27] child_not_1988-child_not_2014;
	array child_any_fdgs_a[27] child_any_fdgs_1988-child_any_fdgs_2014;
	array child_CYF_place_a[27] child_CYF_place_1988-child_CYF_place_2014;
	array child_CE_da_a[27] child_CE_da_1988-child_CE_da_2014;
	array child_YJ_CE_da_a[27] child_YJ_CE_da_1988-child_YJ_CE_da_2014;
	array othchd_any_fdgs_abuse_year_a[27] othchd_any_fdgs_abuse_year_1988-othchd_any_fdgs_abuse_year_2014;
	array othchd_not_year_a[27] othchd_not_year_1988-othchd_not_year_2014;
	array othchd_CYF_place_year_a[27] othchd_CYF_place_year_1988-othchd_CYF_place_year_2014;
	array maternal_edu_a[27] maternal_edu_1988-maternal_edu_2014;
	array cg_cust_year_a[27] cg_cust_year_1988-cg_cust_year_2014;
	array cg_comm_year_a[27] cg_comm_year_1988-cg_comm_year_2014;
	array sup[15] supp_JSHCD_atbirth supp_JSWR_TR_atbirth supp_JSWR_atbirth supp_OTH_atbirth supp_SLP_C_atbirth
		supp_SLP_HCD_atbirth supp_SPSR_atbirth supp_YPP_atbirth supp_YP_atbirth supp_dpb_atbirth supp_ib_atbirth
		supp_othben_atbirth supp_sb_atbirth supp_ub_atbirth supp_ucb_atbirth;
	do snz_uid=1 to 24;
		ageat31dec2014 = mod(snz_uid, 15);
		dob = mdy(12,31,2014) - ageat31dec2014*365 - 100;
		by1 = year(dob);
		do i=1 to 15; sup[i]=0; end;
		if mod(snz_uid,7)=0 then supp_dpb_atbirth=1;
		do y=1988 to 2014;
			if y >= by1 then do;
				ch_total_da_onben_a[y-1987] = mod(snz_uid*y, 5)*60*(mod(snz_uid,3)=0);
				child_not_a[y-1987] = (mod(snz_uid+y, 11)=0);
				child_any_fdgs_a[y-1987] = (mod(snz_uid*y, 13)=0);
				child_CYF_place_a[y-1987] = (mod(snz_uid+2*y, 17)=0);
				child_CE_da_a[y-1987] = (mod(snz_uid*y, 19)=0)*30;
				child_YJ_CE_da_a[y-1987] = 0;
				othchd_any_fdgs_abuse_year_a[y-1987] = (mod(snz_uid+y, 23)=0);
				othchd_not_year_a[y-1987] = (mod(snz_uid*y, 29)=0);
				othchd_CYF_place_year_a[y-1987] = 0;
				maternal_edu_a[y-1987] = mod(snz_uid, 4)/2;
				cg_cust_year_a[y-1987] = (mod(snz_uid, 9)=0)*(y=2010);
				cg_comm_year_a[y-1987] = (mod(snz_uid, 10)=0)*(y=2012);
			end;
		end;
		output;
	end;
	drop i y by1;
	format dob date9.;
run;


data pop_0_14_risk_indicators;
	set pop_0_14_at_year_indicators;

	keep snz_uid 
		ageat&refdate. 
		cyf_risk_&by_year.
		risk_factors_&by_year.
		risk_factors_2plus_&by_year.
		corr_risk_&by_year.
		wi_risk_&by_year.
		maternal_no_edu_&by_year. 	
		WI_onben_ge75_&by_year.
		prop_of_life_onben_&by_year.  
		ch_total_da_onben_&by_year. 
		days_of_life
		child_any_fdgs_&by_year.
		child_CYF_place_&by_year.
		child_CE_da_&by_year.
		child_not_&by_year.
		othchd_any_fdgs_abuse_&by_year.
		othchd_not_&by_year.
		othchd_CYF_place_&by_year.
		maternal_no_edu_&by_year. 
		maternal_edu_&by_year.
		CORR_risk_&by_year. 
		cg_cust_&by_year. 
		cg_comm_&by_year.;
	
	ch_total_da_onben_&by_year.=sum(of ch_total_da_onben_1988-ch_total_da_onben_2014);
	child_not_&by_year.=sum(of child_not_1988-child_not_2014);
	child_any_fdgs_&by_year.=sum(of child_any_fdgs_1988-child_any_fdgs_2014);
	child_CYF_place_&by_year.=sum(of child_CYF_place_1988-child_CYF_place_2014);
	child_CE_da_&by_year.=sum(of child_CE_da_1988-child_CE_da_2014);
	child_YJ_CE_da_&by_year.=sum(of child_YJ_CE_da_1988-child_YJ_CE_da_2014);
	othchd_any_fdgs_abuse_&by_year.=sum(of othchd_any_fdgs_abuse_year_1988-othchd_any_fdgs_abuse_year_2014);
	othchd_not_&by_year.=sum(of othchd_not_year_1988-othchd_not_year_2014);
	othchd_CYF_place_&by_year.=sum(of othchd_CYF_place_year_1988-othchd_CYF_place_year_2014);
	maternal_edu_&by_year.=max(of maternal_edu_1988-maternal_edu_2014);
	cg_cust_&by_year.=sum(of cg_cust_year_1988-cg_cust_year_2014);
	cg_comm_&by_year.=sum(of cg_comm_year_1988-cg_comm_year_2014);

* note: the above variables are summed over all the years 1988 onwards even though many individuals are born well  after 1988;
* they are missing prior to anyones birth date o this does not cause any problema nd just makes the coding simpler;

	****************************************;
	* create WI risk factor;
	****************************************;
	* indicator of being supported by benefit at birth;
	supp_ben_at_birth = max(supp_JSHCD_atbirth,
		supp_JSWR_TR_atbirth,
		supp_JSWR_atbirth,
		supp_OTH_atbirth,
		supp_SLP_C_atbirth,
		supp_SLP_HCD_atbirth,
		supp_SPSR_atbirth,
		supp_YPP_atbirth,
		supp_YP_atbirth,
		supp_dpb_atbirth,
		supp_ib_atbirth,
		supp_othben_atbirth,
		supp_sb_atbirth,
		supp_ub_atbirth,
		supp_ucb_atbirth
		);
	days_of_life = mdy(1,1,2015) - dob;
	prop_of_life_onben_&by_year.= ch_total_da_onben_&by_year./days_of_life;
	WI_onben_ge75_&by_year.= (prop_of_life_onben_&by_year. ge 0.75);

	if ageat&refdate.=0 then
		do;
			if supp_ben_at_birth or WI_onben_ge75_&by_year. then
				WI_risk_&by_year. = 1;
			else WI_risk_&by_year. = 0;
		end;
	else
		do;
			if WI_onben_ge75_&by_year. then
				WI_risk_&by_year. = 1;
			else WI_risk_&by_year. = 0;
		end;

	****************************************;
	* create CYF risk factor;
	****************************************;

	* indicator for the children themselves. But if the child is under 3 then
	  include indicator of their siblings;

	* adding sibling info for 0 and 1 year olds;
	* converting the abuse variables into indicators;
	if ageat&refdate. = 0 then
		do;
			CYF_risk_&by_year. = ((sum(child_any_fdgs_&by_year.>0
				,child_CYF_place_&by_year.>0
				,child_CE_da_&by_year.>0
				,child_not_&by_year.>0
				,othchd_any_fdgs_abuse_&by_year.>0
				,othchd_not_&by_year.>0
				,othchd_CYF_place_&by_year.>0
				))>0);
		end;
	else if ageat&refdate. <=2 then
		do;
			CYF_risk_&by_year. = (sum(child_any_fdgs_&by_year.>0
				,child_CYF_place_&by_year.>0
				,child_CE_da_&by_year.>0
				,othchd_any_fdgs_abuse_&by_year.>0
				,othchd_CYF_place_&by_year.>0
				)>0);
		end;
	else
		do;
			CYF_risk_&by_year. = (sum(child_any_fdgs_&by_year.>0
				,child_CYF_place_&by_year.>0
				,child_CE_da_&by_year.>0
				)>0);
		end;

	****************************************;
	* create mother education risk factor;
	****************************************;
	maternal_no_edu_&by_year. = (maternal_edu_&by_year. in (0, 0.5));

	****************************************;
	* create CG CORR_ections risk factor;
	****************************************;
	CORR_risk_&by_year. = (sum(cg_cust_&by_year., cg_comm_&by_year.)>0);

	****************************************;
	* Count risk factors;
	****************************************;
	risk_factors_&by_year.= sum(WI_risk_&by_year.
		,CYF_risk_&by_year.
		,CORR_risk_&by_year.
		,maternal_no_edu_&by_year.
		,0);
	risk_factors_2plus_&by_year.=(risk_factors_&by_year. ge 2);
run;


* tabulate to check;
proc tabulate data=pop_0_14_risk_indicators missing;
	class ageat&refdate. risk_factors_&by_year. / missing;
	var risk_factors_2plus_&by_year.
		CYF_risk_&by_year.
		corr_risk_&by_year.
		wi_risk_&by_year.
		maternal_no_edu_&by_year.;
	tables ageat&refdate. all,n risk_factors_&by_year.*n 
		(risk_factors_2plus_&by_year.
		CYF_risk_&by_year.
		corr_risk_&by_year.
		wi_risk_&by_year.
		maternal_no_edu_&by_year.)*(mean sum);
run;
