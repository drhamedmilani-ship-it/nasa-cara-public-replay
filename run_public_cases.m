function run_public_cases(method)
% Public, offline numerical reference replay; no private inputs.
% Nc2D/Nc3D are expected collision counts, not probabilities in general.
root=fileparts(mfilename('fullpath'));
method=char(method);
assert(any(strcmp(method,{'Pc2D','Nc2D','Nc3D'})),'Unknown method');
fixture=fullfile(root,'upstream','DataFiles','PcTestCaseCDMs');
outdir=fullfile(root,'results',method); if ~isfolder(outdir), mkdir(outdir); end
old=cd(fixture); restoreDir=onCleanup(@()cd(old)); addpath(fixture);
ref=readtable('CARA_PcMethod_Test_Conjunctions.xlsx');
assert(height(ref)==53,'Unexpected fixture count');
assert(numel(unique(string(ref.Conjunction_ID)))==53,'Duplicate fixtures');
diary(fullfile(outdir,'runtime.log')); closeDiary=onCleanup(@()diary('off'));
fprintf('Runtime: %s / %s\n',version,computer); ver;
try, fprintf('BLAS: %s\n',version('-blas')); catch e, disp(e.message); end
try, fprintf('LAPACK: %s\n',version('-lapack')); catch e, disp(e.message); end
for i=1:height(ref)
    id=char(string(ref.Conjunction_ID(i))); input=[id '.cdm'];
    official=ref.(method)(i); value=NaN; state="ERROR"; reason=""; match="UNMEASURED";
    t=tic;
    try
        assert(isfile(input),'Missing source CDM');
        % Use the exact public comparison driver's wrapper and defaults.
        switch method
            case 'Pc2D', value=PcMultiStep_FromCDM(input);
            case 'Nc2D', [~,value]=PcMultiStep_FromCDM(input);
            case 'Nc3D', [~,~,value]=PcMultiStep_FromCDM(input);
        end
        if isscalar(value) && isreal(value) && isfinite(value) && value>=0
            state="EXECUTED";
        else
            value=NaN; state="INVALID_OUTPUT"; reason="nonfinite or invalid output";
        end
    catch e
        value=NaN; reason=string(getReport(e,'basic','hyperlinks','off'));
        fprintf('%s\n',char(reason));
    end
    seconds=toc(t);
    if state=="EXECUTED" && isfinite(official)
        if value==official, match="Exact";
        else
            match="NoMatch"; levels={'VeryTight','Tight','Loose','VeryLoose'};
            for j=1:numel(levels)
                if isclose(value,official,levels{j}), match=string(levels{j}); break; end
            end
        end
    end
    absError=abs(value-official); relError=NaN; logError=NaN;
    if isfinite(official) && official~=0, relError=absError/abs(official); end
    if value>0 && official>0, logError=abs(log10(value)-log10(official)); end
    row=table(i,string(id),string(method),value,official,absError,relError,logError,seconds,state,match,reason,...
      'VariableNames',{'CaseIndex','Conjunction_ID','Method','NativeValue','StoredReference','AbsoluteError','RelativeError','Log10Error','WallSeconds','Status','OfficialToleranceClass','Reason'});
    writetable(row,fullfile(outdir,sprintf('case_%03d.csv',i))); disp(row);
end
fprintf('Finished all 53 attempts for %s. Errors are not successes.\n',method);
end
