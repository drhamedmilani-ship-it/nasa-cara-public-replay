function run_matched_inputs(mode)
% Public NASA source only. Unexecuted runner; no private inputs.
root=fileparts(mfilename('fullpath')); mode=char(mode);
assert(any(strcmp(mode,{'off_forced','on_forced','off_adaptive','on_adaptive'})));
fixture=fullfile(root,'upstream','DataFiles','PcTestCaseCDMs');
addpath(fullfile(root,'upstream','DistributedMatlab','Utils','CDMAnalysis'));
addpath(fullfile(root,'upstream','DistributedMatlab','ProbabilityOfCollision'));
addpath(fixture); old=cd(fixture); restoreDir=onCleanup(@()cd(old));
ref=readtable('CARA_PcMethod_Test_Conjunctions.xlsx'); assert(height(ref)==53);
assert(numel(unique(string(ref.Conjunction_ID)))==53);
outdir=fullfile(root,'results',mode); if ~isfolder(outdir),mkdir(outdir);end
for i=1:height(ref)
 id=char(string(ref.Conjunction_ID(i))); rec=struct('id',id,'mode',mode,'status','ERROR');
 t=tic;
 try
 [r1,v1,C1,r2,v2,C2,HBR,params]=ConjDecoder([id '.cdm']);
 assert(isscalar(HBR)&&isfinite(HBR)&&HBR>0);
 rec.decoded=struct('r1',r1,'v1',v1,'C1',C1,'r2',r2,'v2',v2,'C2',C2,'HBR',HBR,'params',params);
 rec.decoded_hex=struct('r1',num2hex(r1(:)),'v1',num2hex(v1(:)),'C1',num2hex(C1(:)),'r2',num2hex(r2(:)),'v2',num2hex(v2(:)),'C2',num2hex(C2(:)),'HBR',num2hex(HBR));
 params.apply_covXcorr_corrections=startsWith(mode,'on_');
 params.PreventSDMCCalculation=true;
 if endsWith(mode,'_forced'),params.ForcePc2DCalculation=true;params.ForceNc2DCalculation=true;params.ForceNc3DCalculation=true;end
 [Pc,out]=PcMultiStepWithSDMC(r1,v1,C1,r2,v2,C2,HBR,params);
 rec.selected=Pc; rec.output=out; rec.status='EXECUTED';
 if isfield(out,'Pc2DInfo') && all(isfield(out.Pc2DInfo,{'xmiss','ymiss','xsigma','ysigma'}))
   q=out.Pc2DInfo; values=[q.xmiss,q.ymiss,q.xsigma,q.ysigma,HBR,out.Pc2D];
   rec.kernel_names={'xm','zm','sx','sz','HBR','Pc2D'}; rec.kernel_values=values;rec.kernel_hex=num2hex(values(:));
   rec.kernel_eligible=all(isfinite(values))&&all(values(3:5)>0)&&values(6)>=0;
 else,rec.kernel_eligible=false;end
 catch e,rec.reason=getReport(e,'extended','hyperlinks','off');end
 rec.wall_seconds=toc(t); rec.runtime=version;rec.platform=computer;
 % JSON failure is explicit. Preserve the MAT source output in all cases.
 save(fullfile(outdir,sprintf('case_%03d.mat',i)),'rec','-v7');
 try
 f=fopen(fullfile(outdir,sprintf('case_%03d.json',i)),'w'); assert(f>=0); c=onCleanup(@()fclose(f));fwrite(f,jsonencode(rec),'char');clear c;
 catch e, fprintf('JSON export failed %s: %s\n',id,e.message);end
end
end
