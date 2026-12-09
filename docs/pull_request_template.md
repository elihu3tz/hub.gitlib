## Sample Pull Request Template Description

This is a sample pull request template. You can customize it to fit your project's needs.

Don't forget to commit your template file to the repository so that it can be used for future pull requests!
import subprocess
import os

# Install elan (Lean Version Manager)
print("Installing elan...")
subprocess.run("curl https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh -sSf | sh -s -- -y", shell=True, check=True)

# Configure PATH
elan_bin = os.path.expanduser("~/.elan/bin")
os.environ["PATH"] = f"{elan_bin}:{os.environ['PATH']}"

# Verify elan installation
res = subprocess.run(["elan", "--version"], capture_output=True, text=True)
print(res.stdout)

# Clean directory and set up absolute paths
working_dir = os.path.abspath(os.getcwd())
test3_path = os.path.join(working_dir, "test3.lean")
test4_path = os.path.join(working_dir, "test4.lean")

# Lean 3 setup and run
print("Setting up Lean 3...")
subprocess.run(["elan", "toolchain", "install", "leanprover-community/lean:3.11.0"], check=True)
with open(test3_path, "w") as f:
    f.write("theorem my_lean3_theorem (p q : Prop) : p \\and q -> p := \\fun h, h.left")
res3 = subprocess.run(["elan", "run", "leanprover-community/lean:3.11.0", test3_path], capture_output=True, text=True)
print("Lean 3 execution output:", res3.stdout, res3.stderr)

# Lean 4 setup and run
print("Setting up Lean 4...")
subprocess.run(["elan", "toolchain", "install", "leanprover/lean4:stable"], check=True)
with open(test4_path, "w") as f:
    f.write("theorem my_lean4_theorem (p q : Prop) : p \\and q -> p := fun h => h.left")
res4 = subprocess.run(["elan", "run", "leanprover/lean4:stable", test4_path], capture_output=True, text=True)
print("Lean 4 execution output:", res4.stdout, res4.stderr)
