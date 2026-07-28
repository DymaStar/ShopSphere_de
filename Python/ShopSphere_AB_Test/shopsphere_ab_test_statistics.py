"""ShopSphere A/B test validation.

Runs Welch's independent two-sample t-test for Average Order Value (AOV)
overall and for New/Repeat customer segments.

Segmentation rule:
- New: order placed 0-60 days after signup_date
- Repeat: order placed more than 60 days after signup_date
"""

from pathlib import Path
import numpy as np
import pandas as pd
from scipy import stats

ROOT = Path(__file__).resolve().parents[2]
ORDERS_PATH = ROOT / "data" / "shopsphere_orders.csv"
CUSTOMERS_PATH = ROOT / "data" / "shopsphere_customers.csv"


def welch_test(data: pd.DataFrame, segment: str) -> dict:
    """Calculate AOV difference, lift, Welch p-value and 95% CI."""
    a = data.loc[data["ab_variant"] == "A", "net_amount"].astype(float)
    b = data.loc[data["ab_variant"] == "B", "net_amount"].astype(float)

    mean_a = a.mean()
    mean_b = b.mean()
    difference = mean_b - mean_a
    lift_pct = difference / mean_a * 100

    var_a = a.var(ddof=1) / len(a)
    var_b = b.var(ddof=1) / len(b)
    standard_error = np.sqrt(var_a + var_b)
    degrees_freedom = (var_a + var_b) ** 2 / (
        var_a**2 / (len(a) - 1) + var_b**2 / (len(b) - 1)
    )

    t_statistic = difference / standard_error
    p_value = 2 * stats.t.sf(abs(t_statistic), degrees_freedom)
    critical_value = stats.t.ppf(0.975, degrees_freedom)

    return {
        "segment": segment,
        "orders_a": len(a),
        "orders_b": len(b),
        "mean_a": mean_a,
        "mean_b": mean_b,
        "difference_b_minus_a": difference,
        "lift_pct": lift_pct,
        "p_value": p_value,
        "ci_95_low": difference - critical_value * standard_error,
        "ci_95_high": difference + critical_value * standard_error,
    }


def main() -> None:
    orders = pd.read_csv(ORDERS_PATH, parse_dates=["order_date"])
    customers = pd.read_csv(CUSTOMERS_PATH, parse_dates=["signup_date"])

    experiment = orders.loc[
        (orders["order_date"] >= "2024-06-01")
        & orders["ab_variant"].isin(["A", "B"])
    ].merge(
        customers[["customer_id", "signup_date"]],
        on="customer_id",
        how="inner",
        validate="many_to_one",
    )

    experiment["days_since_signup"] = (
        experiment["order_date"] - experiment["signup_date"]
    ).dt.days
    experiment["customer_type"] = np.where(
        experiment["days_since_signup"].between(0, 60),
        "New",
        "Repeat",
    )

    if len(experiment) != 7355 or experiment["order_id"].nunique() != 7355:
        raise ValueError("Experiment sample validation failed: expected 7,355 unique orders.")

    results = [welch_test(experiment, "Overall")]
    results.extend(
        welch_test(experiment.loc[experiment["customer_type"] == segment], segment)
        for segment in ["New", "Repeat"]
    )

    result_table = pd.DataFrame(results)
    pd.set_option("display.max_columns", None)
    print(result_table.round({
        "mean_a": 2,
        "mean_b": 2,
        "difference_b_minus_a": 2,
        "lift_pct": 2,
        "p_value": 3,
        "ci_95_low": 2,
        "ci_95_high": 2,
    }).to_string(index=False))


if __name__ == "__main__":
    main()
