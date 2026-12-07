"""Marketing Campaign Performance — Streamlit dashboard.

Run:  streamlit run app.py
Data: data/marketing_campaign_dataset.csv (200,000 rows, 2021).
"""
import pandas as pd
import streamlit as st

st.set_page_config(page_title="Marketing Campaign Performance", layout="wide")
st.title("Marketing Campaign Performance")
st.caption(
    "200,000 campaigns, 2021-01-01 to 2021-12-31. "
    "Source: Hugging Face `federicomoreno/marketing-campaign-performance-200k`. "
    "CTR = Clicks / Impressions. No spend/revenue columns exist in this dataset, "
    "so true CPA/ROAS cannot be computed — the cost figure shown is a proxy "
    "(Acquisition_Cost / Clicks), not CPA."
)


@st.cache_data
def load_data():
    df = pd.read_csv("data/marketing_campaign_dataset.csv")
    df["Date"] = pd.to_datetime(df["Date"])
    df["Acquisition_Cost_USD"] = (
        df["Acquisition_Cost"].replace(r"[\$,]", "", regex=True).astype(float)
    )
    df["CTR"] = df["Clicks"] / df["Impressions"]
    df["CPC_proxy"] = df["Acquisition_Cost_USD"] / df["Clicks"]
    return df


df = load_data()

st.sidebar.header("Filters")
channels = st.sidebar.multiselect(
    "Channel", sorted(df["Channel_Used"].unique()), default=sorted(df["Channel_Used"].unique())
)
types = st.sidebar.multiselect(
    "Campaign type", sorted(df["Campaign_Type"].unique()), default=sorted(df["Campaign_Type"].unique())
)
segments = st.sidebar.multiselect(
    "Customer segment", sorted(df["Customer_Segment"].unique()),
    default=sorted(df["Customer_Segment"].unique())
)

f = df[df["Channel_Used"].isin(channels)
       & df["Campaign_Type"].isin(types)
       & df["Customer_Segment"].isin(segments)]
if f.empty:
    st.warning("No campaigns match the selected filters.")
    st.stop()

c1, c2, c3, c4 = st.columns(4)
c1.metric("Campaigns", f"{len(f):,}")
c2.metric("Overall CTR", f"{f['Clicks'].sum() / f['Impressions'].sum():.2%}")
c3.metric("Mean conversion rate", f"{f['Conversion_Rate'].mean():.2%}")
c4.metric("Mean ROI", f"{f['ROI'].mean():.2f}")
c1.metric("Mean Acquisition_Cost", f"${f['Acquisition_Cost_USD'].mean():,.0f}")
c2.metric("Cost-per-click proxy", f"${f['Acquisition_Cost_USD'].sum() / f['Clicks'].sum():.2f}")
c3.metric("Mean engagement", f"{f['Engagement_Score'].mean():.1f} / 10")
c4.metric("Share ROI ≥ 6", f"{(f['ROI'] >= 6).mean():.1%}")

st.subheader("Mean ROI by channel")
by_channel = f.groupby("Channel_Used")["ROI"].mean().sort_values(ascending=False)
st.bar_chart(by_channel)

st.subheader("Overall CTR by channel")
ctr_channel = f.groupby("Channel_Used").apply(
    lambda x: x["Clicks"].sum() / x["Impressions"].sum(), include_groups=False
).sort_values(ascending=False)
st.bar_chart(ctr_channel)

st.subheader("Mean ROI by campaign type")
st.bar_chart(f.groupby("Campaign_Type")["ROI"].mean().sort_values(ascending=False))

st.subheader("Mean conversion rate by engagement band")
f2 = f.assign(
    eng_bin=pd.cut(f["Engagement_Score"], bins=[0, 3, 5, 7, 10],
                   labels=["1-3", "4-5", "6-7", "8-10"])
)
st.bar_chart(f2.groupby("eng_bin", observed=True)["Conversion_Rate"].mean())

st.subheader("Monthly mean ROI")
monthly = f.assign(month=f["Date"].dt.to_period("M").astype(str)).groupby("month")["ROI"].mean()
st.line_chart(monthly)

st.subheader("Filtered data (first 100 rows)")
st.dataframe(f.head(100))
