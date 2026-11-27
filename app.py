import streamlit as st
import pandas as pd
import plotly.express as px

st.set_page_config(page_title="Global E-Commerce Warehouse (3.33M Rows | BigQuery & dbt)", page_icon="🌎", layout="wide")

st.title("🌎 Global E-Commerce Cloud Data Warehouse ($ USD)")
st.markdown("**Architecture:** Google BigQuery (`3.33M+ Raw Rows`) → `dbt` Medallion Transformation (`Staging` → `Gold Marts` + Automated Tests) → Interactive Executive BI")
st.caption("Built by **Oghenemarho Ojagbedavwe** | Analytics Engineer & Data Analyst (`SQL`, `BigQuery`, `dbt`, `Python`, `Streamlit`)")

@st.cache_data
def load_marts():
    cat_df = pd.read_csv("mart_category_profitability.csv")
    funnel_df = pd.read_csv("mart_web_funnel_2_4m.csv")
    country_df = pd.read_csv("mart_country_revenue_usd.csv")
    return cat_df, funnel_df, country_df

cat_df, funnel_df, country_df = load_marts()

# Executive KPI Row
total_rev = country_df['total_revenue_usd'].sum()
total_profit = country_df['total_gross_profit_usd'].sum()
avg_margin = (total_profit / total_rev * 100) if total_rev > 0 else 0
total_sessions = funnel_df['total_sessions'].sum()
total_purchases = funnel_df['purchase_sessions'].sum()

c1, c2, c3, c4, c5 = st.columns(5)
c1.metric("Warehouse Scale", "3.33M Rows")
c2.metric("Completed Revenue ($)", f"${total_rev:,.0f}")
c3.metric("Gross Profit ($)", f"${total_profit:,.0f}")
c4.metric("Global Gross Margin", f"{avg_margin:.2f}%")
c5.metric("Funnel Sessions (2.43M Events)", f"{total_sessions:,}")

st.divider()

# Row 1: Country Revenue & Market Share + Clickstream Conversion Funnel
col1, col2 = st.columns(2)
with col1:
    st.subheader("🌍 Top Global Markets by Completed Revenue ($ USD)")
    top_countries = country_df.head(10).sort_values(by='total_revenue_usd', ascending=True)
    fig_country = px.bar(
        top_countries, x='total_revenue_usd', y='country', orientation='h',
        text='global_revenue_share_pct', color='gross_margin_pct',
        color_continuous_scale='Blues',
        labels={'total_revenue_usd': 'Completed Revenue ($ USD)', 'country': 'Country', 'gross_margin_pct': 'Margin %'}
    )
    fig_country.update_traces(texttemplate='%{text:.1f}% share', textposition='outside')
    st.plotly_chart(fig_country, use_container_width=True)

with col2:
    st.subheader("🚦 2.43M Clickstream Funnel by Traffic Source")
    funnel_melted = funnel_df.melt(
        id_vars='traffic_source',
        value_vars=['total_sessions', 'add_to_cart_sessions', 'purchase_sessions'],
        var_name='Funnel_Stage', value_name='Sessions'
    )
    fig_funnel = px.bar(
        funnel_melted, x='traffic_source', y='Sessions', color='Funnel_Stage', barmode='group',
        color_discrete_sequence=['#1d3557', '#457b9d', '#2a9d8f']
    )
    st.plotly_chart(fig_funnel, use_container_width=True)

st.divider()

# Row 2: Product Category Profitability vs. Return Rate Risk
st.subheader("📦 Global Product Category Profitability vs. Return Rate % (26 Categories)")
col3, col4 = st.columns([1.4, 1])

with col3:
    top_n = st.slider("Filter Top N Categories by Gross Profit ($ USD):", 5, len(cat_df), 12)
    top_cats = cat_df.head(top_n).sort_values(by='completed_gross_profit_usd', ascending=True)
    fig_cat = px.bar(
        top_cats, x='completed_gross_profit_usd', y='product_category', orientation='h',
        color='return_rate_pct', color_continuous_scale='RdYlGn_r',
        labels={'completed_gross_profit_usd': 'Gross Profit ($ USD)', 'product_category': 'Category', 'return_rate_pct': 'Return Rate %'}
    )
    st.plotly_chart(fig_cat, use_container_width=True)

with col4:
    st.markdown("**🚨 Highest Return Rate Categories (Margin Risk Audit)**")
    high_returns = cat_df[['product_category', 'total_items_ordered', 'return_rate_pct', 'gross_margin_pct']].sort_values(by='return_rate_pct', ascending=False).head(10)
    st.dataframe(high_returns, use_container_width=True, hide_index=True)

st.divider()
st.subheader("🔎 Inspect Raw BigQuery + dbt Gold Mart Tables")
tab1, tab2, tab3 = st.tabs(["Country Revenue ($ USD)", "2.43M Web Funnel", "Category Profitability"])
tab1.dataframe(country_df, use_container_width=True, hide_index=True)
tab2.dataframe(funnel_df, use_container_width=True, hide_index=True)
tab3.dataframe(cat_df, use_container_width=True, hide_index=True)
