
load("@bazel_skylib//lib:paths.bzl", "paths")

def _get_dir_path(rctx):
    """Turns the string attr `path` into a path under parent repository."""
    if rctx.attr.parent.repo_name:
        path = rctx.path(paths.join("..", rctx.attr.parent.repo_name, rctx.attr.path))
    else:
        path = rctx.workspace_root.get_child(rctx.attr.path)
    if not path.is_dir:
        fail(
            ("The repository's path is \"%s\" (absolute: \"%s\") but it does not exist or is not " +
             "a directory.") % (rctx.attr.path, path),
        )
    return path

def _relative_repository_impl(rctx):
    path = _get_dir_path(rctx)
    rctx.watch(path)  # In case the target is removed
    rctx.symlink(path, ".")

_relative_repository = repository_rule(
    implementation = _relative_repository_impl,
    attrs = {
        "path": attr.string(mandatory = True),
        "parent": attr.label(mandatory = True),
    },
    local = True,
)

lib_c_dep = module_extension(
    implementation = lambda ctx: _relative_repository(name = "lib_c", path = "third_party/lib_c", parent = "@lib_b",),
)
