
load("@bazel_tools//tools/build_defs/repo:local.bzl", "local_repository")
load("@bazel_skylib//lib:paths.bzl", "paths")

def _get_dir_path(rctx):
    """Turns the string attr `path` into a path object, ensuring that it's a directory."""
    path = rctx.workspace_root.get_child((paths.join(rctx.attr.parent.workspace_root, rctx.attr.path)))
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

relative_repository = repository_rule(
    implementation = _relative_repository_impl,
    attrs = {
        "path": attr.string(
            doc =
                "The path to the directory to make available as a repo.\n\nThe path can be " +
                "either absolute, or relative to the workspace root.",
            mandatory = True,
        ),
        "parent": attr.label(mandatory = True,),
    },
    doc =
        "Makes a local directory that already contains Bazel files available as a repo. This " +
        "directory should contain Bazel BUILD files and a repo boundary file already.",
    local = True,
)

def lib_c_dep_impl(ctx):
    relative_repository(
        name = "lib_c",
        path = "third_party/lib_c",
        parent = "@lib_b",
    )

lib_c_dep = module_extension(
    implementation = lib_c_dep_impl,
)
