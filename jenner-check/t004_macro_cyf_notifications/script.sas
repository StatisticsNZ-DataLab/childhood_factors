/* the macros below are copied from tsy-chhd/cyf-rules-macros.sas */
%macro CYF_notifications(ref_id,dateofbirth,st,end,prefix,suffix);

* this is expected to be called in a datastep where a dataset of CYF/YJ events
* are being processed. Can be events relating to the individual themselves
* or it might be relating to other people (eg their siblings/caregivers) ;

* creates counts of CYF notifications, police FV notifications and YJ referrals;
* for an interval  starting at dateofbirth + st years;
*                  ending at dateofbirth + end years;

* prefix - is the first word in the name of the variables created;
*          can be anything but we use child = for reference child  
*          or othchild = sibling;  
* suffix - is the last part of the name of variables created;
*          can be anything but at_age, or by_age or at_birth are 
*          what was expected ;  


  			if first.&ref_id. then do;

			                        &prefix._not_&suffix. =0;
			                        &prefix._Pol_FV_not_&suffix. =0;
			                      	&prefix._YJ_referral_&suffix. =0;

			end;

			if Business_Area in ('CNP','UNK') and 
			intnx('YEAR',&dateofbirth., &st.,'sameday') lt 
             event_Start_Date le intnx('YEAR',&dateofbirth., &end.,'sameday') then do;
                       if NOTIFIER_ROLE_GROUP	 not in ('PFV') then do;
			                      &prefix._not_&suffix. + 1;
			                                end;
			end;

			if Business_Area in ('CNP','UNK') and 
           intnx('YEAR',&dateofbirth., &st.,'sameday') lt event_Start_Date le
                     intnx('YEAR',&dateofbirth., &end.,'sameday') then do;

			                        if NOTIFIER_ROLE_GROUP	 in ('PFV') then do;
			                                &prefix._Pol_FV_not_&suffix. + 1;
			                        end;
			end;

			if Business_Area in ('YJU') and 
         intnx('YEAR',&dateofbirth., &st.,'sameday') lt event_start_Date 
           le intnx('YEAR',&dateofbirth., &end.,'sameday') then do;
								&prefix._YJ_referral_&suffix.+1;
			end;

%mend;

%macro cyf_findings(ref_id,dateofbirth,st,end,prefix,suffix);

                if first.&ref_id. then do;

                        &prefix._fdgs_neglect_&suffix.=0;
                        &prefix._fdgs_phys_abuse_&suffix.=0;
                        &prefix._fdgs_sex_abuse_&suffix.=0;
                        &prefix._fdgs_emot_abuse_&suffix.=0;
                        &prefix._fdgs_behav_rel_&suffix.=0;
						&prefix._fdgs_sh_suic_&suffix.=0;
						&prefix._any_fdgs_abuse_&suffix.=0;
                end;

                if intnx('YEAR',&dateofbirth., &st.,'sameday') 
                   lt finding_date le intnx('YEAR',&dateofbirth., &end.,'sameday') 
          then do;

                        if abuse_type='BRD' then do;
                                &prefix._fdgs_behav_rel_&suffix. + 1;
                        end;
                        if abuse_type='EMO' then do;
                                &prefix._fdgs_emot_abuse_&suffix. + 1;
                        end;
                        if abuse_type='NEG' then do;
                                &prefix._fdgs_neglect_&suffix. + 1;
                        end;
                        if abuse_type='PHY' then do;
                                &prefix._fdgs_phys_abuse_&suffix. + 1;
                        end;
                        if abuse_type='SEX' then do;
                                &prefix._fdgs_sex_abuse_&suffix. + 1;
                        end;
						if abuse_type in ('SHS', 'SHM','SUC') then do;
                                &prefix._fdgs_sh_suic_&suffix. + 1;
                        end;
						if abuse_type in ('EMO','NEG','PHY','SEX') then do;
                                &prefix._any_fdgs_abuse_&suffix. + 1;
                        end;

                end;
%mend;
%macro cyf_placements(ref_id,dateofbirth,st,end,prefix,suffix);

			if first.&ref_id. then do;

			                        &prefix._CYF_place_&suffix.=0;
									&prefix._YJ_place_&suffix.=0;
			end;

			if intnx('YEAR',&dateofbirth., &st.,'sameday') lt 
event_Start_Date le intnx('YEAR',&dateofbirth.,&end.,'sameday') 
and event_duration ge 28 and business_area in('CNP','UNK') then do;

			                      &prefix._CYF_place_&suffix. + 1;
			                                
			end;
						if intnx('YEAR',&dateofbirth., &st.,'sameday') 
lt event_Start_Date le intnx('YEAR',&dateofbirth., &end.,'sameday') 
and event_duration ge 28 and business_area='YJU' then do;

			                      &prefix._YJ_place_&suffix. + 1;
			                                
			end;
%mend;


/* caller: mock CYF events for three children */
data events;
	input snz_uid dob :date9. event_start_date :date9. business_area $ notifier_role_group $ abuse_type $ event_duration;
	finding_date = event_start_date;
	format dob event_start_date finding_date date9.;
	datalines;
1 01JAN2008 01MAR2009 CNP PFV EMO 10
1 01JAN2008 01JUN2010 CNP SCH NEG 40
1 01JAN2008 01JUN2011 YJU POL PHY 60
2 15MAY2005 20JUL2006 UNK PFV SEX 5
2 15MAY2005 20JUL2012 CNP NGO SHS 30
3 30SEP2010 01JAN2013 CNP SCH BRD 90
;
run;

proc sort data=events;
	by snz_uid event_start_date;
run;

data cyf_summary;
	set events;
	by snz_uid;
	%CYF_notifications(snz_uid,dob,0,5,child,by5);
	%cyf_findings(snz_uid,dob,0,5,child,by5);
	%cyf_placements(snz_uid,dob,0,5,child,by5);
	if last.snz_uid then output;
	keep snz_uid child_:;
run;

proc print data=cyf_summary;
	var snz_uid child_not_by5 child_pol_fv_not_by5 child_yj_referral_by5 child_cyf_place_by5 child_any_fdgs_abuse_by5;
run;
