"""Keep virtual environments out of Rope's project-source index."""

import os


def project_opened(project):
    root = project.root.real_path
    ignored = list(project.prefs.ignored_resources)
    for current, directories, files in os.walk(root, followlinks=False):
        if "pyvenv.cfg" in files:
            relative = os.path.relpath(current, root).replace(os.sep, "/")
            if relative != ".":
                ignored.append(relative)
            directories[:] = []
            continue
        directories[:] = [
            name for name in directories
            if not project.is_ignored(
                project.get_folder(os.path.relpath(os.path.join(current, name), root).replace(os.sep, "/"))
            )
        ]
    project.prefs.set("ignored_resources", ignored)
