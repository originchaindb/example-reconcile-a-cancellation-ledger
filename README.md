# Reconcile a cancellation ledger

**Cruise bookings** · [Watch the animated Workbench lesson](https://originchaindb.com/university/#3903) · [Market Store](https://originchaindb.com/university/animated/market-store/index.html#reconcile-a-cancellation-ledger)

**Can a cancellation arrive before the booking?** A cruise ledger receives bookings and reversals from different systems. A negative balance tells us a piece of the story might be missing.

Give a booking one token and take it away for a cancellation. If the pile goes below zero, look for an earlier event.

## Get the project

Use Python 3.12. The included sample is fictional. You can start with the offline preview without credentials.

```sh
git clone https://github.com/originchaindb/example-reconcile-a-cancellation-ledger.git
cd example-reconcile-a-cancellation-ledger
python3 -m venv .venv
source .venv/bin/activate
python run.py --check
```

On Windows activate the environment with `.venv\Scripts\Activate.ps1`. The preview uses SQLite in memory. For the actual OriginChainDB exercise, continue below.

## Sample data

The editable input is [sample.json](sample.json). Each row has a unique `id`.

| id | booking | delta |
| --- | --- | --- |
| A | Cabin1 | 1 |
| B | Cabin1 | -1 |
| C | Cabin2 | 1 |
| D | Cabin3 | -1 |

## Connect OriginChainDB

1. Create or choose a **development** database in [OriginChainDB](https://originchaindb.com/). Open **Connect** and copy its complete HTTPS database URL. Use a database access token that can create, insert into and read the sample table. Leave production data out of the exercise.
2. In a Bash or Zsh terminal, install the [Python SDK](https://github.com/originchaindb/originchaindb-python) and set the connection for this session. Paste the token at the hidden prompt. Keep it out of files and source control.

```sh
python -m pip install -r requirements.txt
export OC_URL='https://replace-with-the-database-address-from-Connect'
printf 'Database token > '
read -rs OC_TOKEN
echo
export OC_TOKEN
python run.py --live --load --check
```

3. The first load creates `unishop.ledger` and inserts the sample. Rerun with `python run.py --live --check` to read it without loading again. If a load fails partway, inspect that table first and start the exercise in a fresh sandbox. The script never drops an existing table.
4. To follow along in Workbench instead, open SQL and run [workbench.sql](workbench.sql) one statement at a time. Skip CREATE and INSERT if the sample already exists.

## Read the results

### 1. Inspect the data

```sql
SELECT booking, SUM(delta) AS balance
FROM unishop.ledger
GROUP BY booking
ORDER BY booking;
```

Add each cabin's changes. Cabin one balances. Cabin two has a booking. Cabin three has only a reversal.

### 2. Answer the question

```sql
SELECT booking
FROM unishop.ledger
GROUP BY booking HAVING SUM(delta) < 0;
```

Keep negative totals. Cabin three needs a history check. A late booking event could explain the difference.

```json
[
  {
    "booking": "Cabin3"
  }
]
```

[expected.json](expected.json) contains both results captured on OriginChainDB. The check compares row values and counts without requiring a particular display order.


## Try a change

Try inserting the original booking for cabin three. Check that the balance returns to zero.

Edit a local copy of `sample.json` and run `python run.py`. Leave off `--check` when you change the input. For a new connected run, use a fresh development database. Clear the terminal variables when you finish with `unset OC_TOKEN OC_URL`.
