# Vulnerability Analysis & Patching 

This document outlines the complete analysis, patching, and validation workflow, from `crash_input` to `js.patch`. 

## 1. Locating the Vulnerability 

Our first step was to find the root cause of the crash identified by `crash_input`.

we created a temporary `fixed/Dockerfile` that re-compiled `js.c` using the `-fsanitize=address` (ASan) flag. We then ran this ASan-enabled program (`js_debug`) against the `crash_input`.

**Analysis Results (from the ASan Report):**

* **Vulnerability Type:** `global-buffer-overflow`.
* **File:** `js.c`.
* **Function:** `next_token`.
* **Line Number:** **Line 40**.

## 2. Patching the Vulnerability

### Root Cause

The ASan report pointed directly to line 40 of `js.c`:

```c
// js.c Line 40
while (isalnum(*src)) current.text[i++] = *src++;
The problem is:

current is a global variable of type Token.

The Token struct contains a fixed-size buffer: char text[64];.

The while loop has no bounds checking when copying characters.

Our crash_input provided an identifier (variable name) longer than 64 characters(As seen in the crash_input, its a very long string). This caused i to exceed 63, leading to the program writing data outside the bounds of the current.text buffer and corrupting memory, which triggered the overflow.

######Patching Strategy
The only way to fix this vulnerability is to add bounds checking.

Determine Bounds: The buffer size is 64. We must reserve at least one byte for the \0 null terminator (written on line 41). Therefore, the while loop must write a maximum of 63 characters (indices 0 through 62).

Implement Fix: The loop must stop when i reaches 63. We achieve this by adding the condition i < 63.

Before: while (isalnum(*src))

After: while (isalnum(*src) && i < 63)



## 3. Validating the Fix


Our fixed/run.sh script proves this with a side-by-side demonstration:

Compile Both: The Dockerfile compiles both js_vulnerable (Before patch, with ASan) and js_fixed (After patch).

run.sh then executes both programs, feeding the same crash_input to each.

Demonstration Results:

Comparison 1 (Before): Running js_vulnerable resulted in the red ASan crash report, confirming the global-buffer-overflow.

Comparison 2 (After): Running js_fixed:

There was no ASan crash report.

Instead, the program survived the parse loop and continued executing until it reached line 150, where it determined the crash_input was syntactically invalid (missing an = after the long string).

The program safely printed its own logical error, Expected '=', and exited normally via exit(1).



The run.sh script automatically captures this Expected '=' message and uses it to auto-validate that the fix was successful.


### Logic of the Problematic Code Segment

The `Expected '='` message comes from **Line 150** of `js.c`, inside the `parse_statement` function. Here is the logic:

c
void parse_statement() {
    if (current.type == TOKEN_LET) { // 146: Parse "let"
        next_token(); // 147: (Call next_token, which goes to line 40)
        if (current.type != TOKEN_ID) { ... } 
        ...
        next_token(); // 149: (Call next_token again)
        if (current.type != TOKEN_ASSIGN) { // 150: Expect an '='
            printf("Expected '='\n"); // 150: If not found, print error
            exit(1);
        }
        ...

### Execution Flow "Before Fix"
1. The program executes to line 147, calling next_token to parse the extra-long identifier in crash_input.

2. next_token jumps to the while loop on line 40.

3. Because there are no bounds checks, the while loop causes a buffer overflow.

4. The program crashes immediately on line 40 (as shown in the ASan report).

5. Conclusion: The program never gets a chance to return to the parse_statement function to execute the check on line 150. It "dies" before it can ever print Expected '='.

### Execution Flow "After Fix"
1. The program executes to line 147, calling next_token.

2. next_token jumps to the patched line 40 (... && i < 63).

3. The patch takes effect: The while loop stops safely when i reaches 63. The memory overflow is successfully prevented.

4. next_token returns safely.

5. Conclusion: The program survives and execution continues. It returns to parse_statement and executes down to line 150.

6. On line 150, it finds no = in crash_input, so it follows its design, prints the logical error Expected '=', and exits safely with exit(1).

####4. How to Run
Commands are as follows:
(1)Navigate to the fixed directory
(2)chmod +x run.sh
(3)./run.sh
