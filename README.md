<img src="docs/icon.png" width="88" alt="SpendWise icon">

# SpendWise

Track what you spend and what you still have to do. Everything is saved on the phone, so there is no account to make.

SpendWise is the week 1 project of the [Imaginati Flutter cohort](https://cohorts.imaginati.in), where beginners build four apps in 30 days.

| Expenses | To-do list | Dashboard |
|---|---|---|
| <img src="docs/expenses.png" width="240" alt="A list of expenses with a total and a form to add one"> | <img src="docs/todo.png" width="240" alt="Open tasks above finished ones"> | <img src="docs/dashboard.png" width="240" alt="Total spent, today's spending and tasks done"> |

## What it does

- Add an expense with a title, amount, category and date
- See the total, or filter the list to one day
- Keep a to-do list, with finished tasks moving to the bottom
- Swipe an expense or a task left to delete it
- See the day's numbers on a dashboard

## Run it

You need [Flutter](https://docs.flutter.dev/get-started/install) 3.50 or newer.

```bash
git clone https://github.com/Adj82/spend_wise.git
cd spend_wise
flutter pub get
flutter run
```

Run the tests with `flutter test`.

## How the code is laid out

```
lib/
  main.dart     App theme, the lists of expenses and tasks, loading and saving
  models/       Expense and Todo, and how each becomes JSON
  screens/      Expenses, to-do list and dashboard
  widgets/      The cards, tiles and backdrop the screens share
  utils/        Writing amounts in rupees
```

## What you learn by building it

- **Widgets and layout:** `Column`, `Row`, `ListView.builder`, Material 3 cards and forms
- **State:** keeping the data in one parent with `setState`, and passing callbacks down to the screens
- **Saving data:** turning objects into JSON and storing them with `shared_preferences`
- **Good habits:** checking input before using it, and tests for the parts that matter

## Try adding

1. A category of your own, with its icon
2. Editing an expense by tapping it
3. A monthly total on the dashboard
4. Dark mode
