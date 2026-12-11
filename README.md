# dc-oddball-assessment

A dbt project that applies the January baseline and February and March deltas, then reports on the resulting end-of-March support data.

## Reproduce the results

1. Open the project in dbt Studio with a BigQuery development connection, or use dbt v2 Stable with a BigQuery profile named `default`. The project uses the raw CSVs checked in under `seeds/` and has no package dependencies.
2. From the project root, build the seeds, staging models, snapshots, current-state marts, and report in dependency order. This also runs the selected data tests.

   ```sh
   dbt build --select +support_report +dim_agents_current
   ```

3. Compile the analysis to resolve its dbt refs to your BigQuery relations.

   ```sh
   dbt compile --select path:analyses/business_questions.sql
   ```

4. Open `target/compiled/oddball/analyses/business_questions.sql` and run its statements in order in BigQuery. The first three use `support_report`; the last two use the current interaction fact to explain the call results and illustrate the work-time proxy.

## Business answers

1. **Q1 interactions by center:** Boston MA NE **13**, Atlanta GA SE **8**, and Richmond VA E **7**. These are sums of `total_interactions` across the report's month and department rows for each center.
2. **Highest-volume month: February**, with **11** interactions versus **7** in January and **10** in March. The report assigns months using the source `timestamp` in `America/New_York`, which observes daylight saving time. This field can change in a delta; use `interaction_start` instead if the business wants to measure intake by when the interaction actually began.
3. **Longest average phone call: Boston, 12.73 minutes** (140 phone minutes across 11 calls), versus 12.40 in Richmond and 10.80 in Atlanta. Divide report phone minutes by the number of calls; averaging the report's subgroup totals weights each subgroup equally. All 21 Q1 phone calls had a recorded duration.

   **What may explain Boston's average?** Sarah Johnson handled five of Boston's 11 calls. Her calls lasted 14–21 minutes and averaged 18 minutes. All five ended five minutes after the recorded resolution, as did one other Boston call. These intervals help explain the higher measured duration, but the timestamps don't show whether the agent was wrapping up, waiting, or doing something else.

   **How to measure agent work time:** Use elapsed time from interaction start to recorded resolution as a proxy, summarized by agent and channel. Publish valid-record counts and flag missing or negative intervals. For active work time, capture agent-state events and sum active handling and after-contact work separately from queue, hold, and customer wait time.

The report uses the end-of-March dimension state. Interactions referencing a deleted category are retained and reported under `Unknown`.
