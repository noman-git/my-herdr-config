// A Cmd-click on a local text file in a terminal opens it in nvim, in a split to the right of the
// clicked pane, at the link's line (herdr-nvim). Pictures, PDFs, folders, other binary files,
// remote files and web links go on to the next handler.

import { exec, home } from "herdr";

async function isText(path) {
  const r = await exec("file", ["-b", "--mime-type", "--mime-encoding", path], { timeout: 3000 }).catch(() => null);
  if (r?.code !== 0) return false;
  const [type, charset] = r.stdout.split("\n")[0].trim().split(/;\s*charset=/);
  return type === "inode/x-empty" || (!type.startsWith("inode/") && Boolean(charset) && charset !== "binary");
}

export async function handleLink({ link, source }) {
  if (link.kind !== "file" || !link.path || source.machine) return "pass";
  if (!(await isText(link.path))) return "pass";
  const args = [...(source.pane ? ["--pane", source.pane] : []), link.path];
  if (link.line) args.push(String(link.line), ...(link.column ? [String(link.column)] : []));
  const r = await exec(`${home()}/.local/bin/herdr-nvim`, args, { timeout: 20000 }).catch(() => null);
  return r?.code === 0 ? "handled" : "pass";
}
