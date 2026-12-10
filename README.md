# C++ Compiler Setup on Windows Using VS Code

This guide explains how to install and configure a **C++ development environment on Windows using Visual Studio Code, MSYS2, and GCC/G++**.

---

## 📋 Requirements

Before starting, you need:

1. Windows OS
2. Visual Studio Code
3. Microsoft C/C++ Extension
4. MSYS2
5. GCC / G++ Compiler
6. Windows Environment Variables

---

# Step 1 – Install Visual Studio Code

1. Download Visual Studio Code from the official website:

   https://code.visualstudio.com/

2. Install Visual Studio Code on your Windows computer.
3. Open Visual Studio Code.

---

# Step 2 – Install the C/C++ Extension

1. Open Visual Studio Code.
2. Press:

   `Ctrl + Shift + X`

3. This opens the **Extensions** panel.
4. Search for:

   **C/C++**

5. Select the extension developed by **Microsoft**.
6. Click **Install**.

---

# Step 3 – Install the MSYS2 C++ Compiler

MSYS2 provides the GCC/G++ compiler required to compile C++ programs on Windows.

### 3.1 Download MSYS2

Download the MSYS2 installer from:

https://github.com/msys2/msys2-installer/releases/download/2026-11-20/msys2-x86_64-20261120.exe

> **Note:** MSYS2 releases may change over time. If this specific installer is unavailable, use the latest official MSYS2 release.

### 3.2 Install MSYS2

1. Run the downloaded installer.
2. Complete the installation using the default options unless you have a specific reason to change them.
3. After installation, open:

   **MSYS2 UCRT64**

### 3.3 Install GCC / G++

In the **MSYS2 UCRT64 Terminal**, run:

```bash
pacman -S --needed mingw-w64-ucrt-x86_64-gcc
```

Press **Enter**.

If you see:

```text
Proceed with installation? [Y/n]
```

Type:

```text
Y
```

Then press **Enter**.

Wait until the installation is completed.

---

# Step 4 – Verify the C++ Compiler

Inside the **MSYS2 UCRT64 Terminal**, execute:

```bash
g++ --version
```

If GCC/G++ version information appears, the compiler has been installed successfully.

Example:

```text
g++ (Rev...) 16.2.0
```

The exact version may be different depending on the installed MSYS2 package.

---

# Step 5 – Configure Windows Environment Variables

To allow Visual Studio Code and other Windows applications to access `g++`, add the MSYS2 UCRT64 compiler directory to the Windows `Path`.

The compiler directory is:

```text
C:\msys64\ucrt64\bin
```

> If you installed MSYS2 in a different location, use the corresponding `ucrt64\bin` directory.

---

## 5.1 Open Environment Variables

1. Press:

   **Windows + S**

2. Search for:

   **Environment Variables**

3. Select:

   **Edit the system environment variables**

4. In the **System Properties** window, click:

   **Environment Variables**

---

## 5.2 Add the Compiler to PATH

Under **User variables for your username**:

1. Find:

   `Path`

2. Select `Path`.
3. Click **Edit**.
4. Click **New**.
5. Add:

   ```text
   C:\msys64\ucrt64\bin
   ```

6. Click **OK**.
7. Click **OK** again.
8. Click **OK** to close the remaining window.

---

# Step 6 – Restart and Verify VS Code

After modifying the Windows environment variables, restart Visual Studio Code.

1. Close VS Code completely.
2. Reopen VS Code.
3. Open your C++ project folder.
4. Open the VS Code integrated terminal.

Use:

```text
Ctrl + ~
```

Then execute:

```bash
g++ --version
```

If the GCC version appears, VS Code can access the compiler successfully.

---

# Step 7 – Create a C++ Program

Create a C++ source file with the `.cpp` extension.

For example:

```text
main.cpp
```

Add a simple program:

```cpp
#include <iostream>

int main() {
    std::cout << "Hello, World!" << std::endl;
    return 0;
}
```

Save the file.

---

# Step 8 – Compile the C++ Program

Open the VS Code integrated terminal.

Make sure the terminal is inside the directory containing your `.cpp` file.

Compile the program using:

```bash
g++ filename.cpp -o filename.exe
```

For example:

```bash
g++ main.cpp -o main.exe
```

If there are no compilation errors, an executable file will be created.

Example:

```text
main.cpp
main.exe
```

---

# Step 9 – Run the C++ Program

Run the generated executable using:

```bash
.\filename.exe
```

For example:

```bash
.\main.exe
```

---

# Step 10 – Verify the Output

You should see the program output in the VS Code terminal.

For the example program above:

```text
Hello, World!
```

If the program executes successfully, your C++ compiler setup is complete.

---

# 🔧 Complete Workflow

The overall development workflow is:

```text
Write C++ Code
      ↓
Save .cpp File
      ↓
Open VS Code Terminal
      ↓
g++ filename.cpp -o filename.exe
      ↓
Compilation Successful
      ↓
.\filename.exe
      ↓
Program Output
```

---

# 🧪 Quick Verification

You can verify the complete setup using these commands:

### Check GCC

```bash
g++ --version
```

### Compile

```bash
g++ main.cpp -o main.exe
```

### Run

```bash
.\main.exe
```

Expected output:

```text
Hello, World!
```

---

# 📁 Example Project Structure

A basic C++ project can look like this:

```text
cpp-project/
│
├── main.cpp
└── main.exe
```

For larger projects, you can organize your files like:

```text
cpp-project/
│
├── src/
│   └── main.cpp
│
├── include/
│   └── example.h
│
├── build/
│
├── README.md
└── .gitignore
```

---

# ⚠️ Troubleshooting

## `g++` is not recognized

If you see an error similar to:

```text
'g++' is not recognized as an internal or external command
```

Check that this directory was added to the Windows `Path`:

```text
C:\msys64\ucrt64\bin
```

Then:

1. Close VS Code.
2. Close the terminal.
3. Reopen VS Code.
4. Open a new terminal.
5. Run:

```bash
g++ --version
```

---

## Compiler works in MSYS2 but not in VS Code

Make sure you added:

```text
C:\msys64\ucrt64\bin
```

to the Windows environment `Path`.

Then completely restart VS Code.

---

## Compilation error

Check that:

- The `.cpp` file is saved.
- The terminal is opened in the correct project directory.
- The filename is correct.
- Your C++ syntax is correct.

For example:

```bash
g++ main.cpp -o main.exe
```

---

# 📝 Important Notes

- Keep MSYS2 installed after configuring the compiler.
- Restart VS Code after modifying environment variables.
- Always make sure the terminal is in the correct project directory.
- Use the **MSYS2 UCRT64** environment when installing the UCRT64 GCC toolchain.
- The VS Code terminal can remain open while you work.
- A compiler setup does **not** automatically monitor or record keyboard activity.
- Only use keyboard-monitoring software on devices and accounts that you own or have explicit authorization to test.

---

# 🛠️ Tools Used

| Tool | Purpose |
|---|---|
| Visual Studio Code | Code editor |
| Microsoft C/C++ Extension | C++ language support |
| MSYS2 | Unix-like development environment and package manager |
| GCC / G++ | C++ compiler |
| Windows PATH | Allows `g++` to be accessed from terminals |

---

# ✅ Setup Completed

Your Windows C++ development environment is now configured with:

```text
Visual Studio Code
        +
Microsoft C/C++ Extension
        +
MSYS2
        +
GCC / G++
        +
Windows PATH
        ↓
   C++ Development
```

You can now write, compile, and run C++ programs directly from Visual Studio Code.
