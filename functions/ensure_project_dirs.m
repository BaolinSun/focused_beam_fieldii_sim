function ensure_project_dirs(cfg)
%ENSURE_PROJECT_DIRS Create output folders if they do not exist.

dirs_to_create = {
    cfg.paths.data_dir
    cfg.paths.results_dir
    cfg.paths.docs_dir
    cfg.paths.functions_dir
};

for i = 1:numel(dirs_to_create)
    if ~isfolder(dirs_to_create{i})
        mkdir(dirs_to_create{i});
    end
end
end
