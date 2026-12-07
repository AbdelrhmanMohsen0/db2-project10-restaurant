# Restaurant Database Project — Oracle SQL Developer Setup

Follow these steps to open and run this project in **Oracle SQL Developer**.

## 1. Import Connections (`CONNECTIONS.json`)

1. Open Oracle SQL Developer.
2. In the **Connections** panel (left sidebar), right-click **Oracle Connections** and select **Import Connections...**.
3. Click **Browse**, select `CONNECTIONS.json` from this folder, select **Remove all passwords from the exported connections** (instead of the default **Use a key to decrypt all passwords**), and click **Next**.
4. Select all connections (`DBA`, `MANAGER`, `USER1`, `USER2`) and click **Finish**.

### Passwords
- **`MANAGER`, `USER1`, `USER2`**: Password is `123` (available after running `01_dba_setup.sql` and `02_manager_setup_and_session.sql`).
- **`DBA` (`sys` as `SYSDBA`)**: Use the `SYS` password you set up during Oracle installation.

> **Tip:** To avoid entering passwords repeatedly, right-click any connection -> **Properties**, enter the password, and check **Save Password**.

---

## 2. Open All SQL Files

1. Go to **File** -> **Open...** (or press `Ctrl + O`).
2. Select all `.sql` files in the project folder (`00_reset_cleanup.sql` through `07_concurrency_blocking_deadlock.sql`) and click **Open** (or drag and drop them into SQL Developer).

---

## 3. Set the Connection for Each File

With a `.sql` file tab active, select its connection from the **Connection dropdown** in the **top-right corner** of the SQL Worksheet toolbar:

| File | Connection |
| :--- | :--- |
| `00_reset_cleanup.sql` | `DBA` |
| `01_dba_setup.sql` | `DBA` |
| `02_manager_setup_and_session.sql` | `MANAGER` |
| `03_user1_schema_and_data.sql` | `USER1` |
| `04_user2_transactions_and_privs.sql` | `USER2` |
| `05_user1_trigger_functions_proc.sql` | `USER1` |
| `06_user1_report_query_views.sql` | `USER1` |
| `07_concurrency_blocking_deadlock.sql` | Multiple (`USER1`, `USER2`, `MANAGER`) |

---

## 4. Clean Up Existing Users (`00_reset_cleanup.sql`)

Before running the setup scripts, run `00_reset_cleanup.sql` using the **`DBA`** connection to drop any existing users or roles with the same names (`USER1`, `USER2`, `MANAGER_USER`, `MANAGER_ROLE`) and start from a clean state. *(You can ignore any "user/role does not exist" errors if they haven't been created yet.)*

---

## 5. Running `05_user1_trigger_functions_proc.sql` and `06_user1_report_query_views.sql`

For these two files, it is better to run them **one block/statement at a time** (highlight a block and press `Ctrl + Enter` / **Run Statement**) instead of running the entire script at once, so that each report and query output is displayed clearly.

---

## 6. Running `07_concurrency_blocking_deadlock.sql`

This file demonstrates blocking and deadlocks across concurrent sessions, so it must be run using **multiple connections at the same time** (`USER1`, `USER2`, and `MANAGER`).

- **Split vertically:** You can right-click the file tab and split the editor vertically (**Split Vertically** / **New Document Tab Group**), or open multiple views/unshared worksheets (`Ctrl + Shift + N`), and select a different connection (`USER1`, `USER2`, `MANAGER`) from the top-right dropdown for each pane so you can execute each session's statements side by side.
