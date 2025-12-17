# Singapore Housing Price Forecast
In this project, the goal was to apply techniques learned in class and create a model that is interpretable and statistically sound. Although the exact date range of the dataset is unknown, the data source can be found in the references below.

# Key Feature Engineering Steps
## Location
The variable 'town' was categorized based on the maturity classification of housing districts defined by PropertyGuru (September 2023). Of Singapore’s 26 districts, 10 are classified as non-mature, while the remaining 16 are mature districts. Mature districts are more developed and are better equipped with amenities and public transport infrastructure. We also grouped the town into the five regions: Central, East, North, North-East, and West. This will better help us understand if general areas in Singapore have trending prices. For example, the Central region would likely be more expensive due to its closer proximity to the Central Business District

## Storey
To convert storey_range to a numeric variable, we obtained the middle value by taking the mean of the levels in each group (storey_mid). The middle value is then used to represent the storey. These values are also categorised into “Low”, “Mid”, “High”, and “Very High” under storey_group. Low floors are 1 to 4, middle floors are 5 to 8, high floors are 8 to 14, and all remaining floors are very high floors.

## Flat Model
We observe that there are too many categories for flat_model. Consequently, we merged similar flat models based on either their naming conventions or their observed characteristics. The variables remaining_lease and floor_area_sqm were chosen as the key criteria because they strongly influence the resale value. Put differently, we are more likely to pay a higher price for a bigger house with a longer lease. After the conversion, the following image shows the new categories:

<img width="786" height="447" alt="image" src="https://github.com/user-attachments/assets/c6ce5ab2-5562-490e-907a-fa356cb63917" />

The consolidated groups are as follows:
- Maisonette and Improved-Maisonette → Maisonette
- Premium Apartment, Premium Apartment Loft, and Premium Maisonette → Premium
- 2-Room, 3Gen, DBSS, Type S1, and Type S2 → Special
- Model A, Model A-Maisonette, and Model A2 → Model A
- Multi-Generation and New-Generation → Generation

Data Transformations:
- resale_price: log-transformed (dependent variable)
- floor_area_sqm: log-transformed
- remaining_lease: min-max scaled to 0-1 range (where 0 = 0 years, 1 = 99 years)
- Categorical variables: dummy-coded with Central region and Mature estates as reference categories

# Model Selection Methodology

## Initial Intuition
Through intuitive expectation, a larger home located on higher floors within mature estates in a convenient region, and with longer remaining leases, will naturally command higher prices. Moreover, we found that there is a temporal effect or market trend over time regarding the median resale price. Consequently, the following features were selected: (i) floor_area_sqm, (ii) region, (iii) remaining_lease, (iv) storey_group, (v) quarter, and (vi) maturity. However, we decided to remove the quarter with the reasoning detailed in the next section.

## Exclusion of Temporal Features
<img width="757" height="218" alt="image" src="https://github.com/user-attachments/assets/b734df37-8d22-4ac3-b033-f466fe1bdb2e" />

There is a positive correlation across all regions between the median resale price and both quarters and months. This suggests that resale prices tend to increase as the year progresses, with the exception being Q4 for the Central region. However, for our dataset, we did not have the year of sale; we must be wary that without information on the year, we are unable to dive deeper into the underlying cause or the consistency of such behaviour.

## Experimentation with the Removal of Outliers and High-Leverage Points
<img width="650" height="432" alt="image" src="https://github.com/user-attachments/assets/8ca69495-c894-4353-8954-e8307f01f1b0" />

In order to identify outliers, we plotted the Studentised Residuals against the fitted values and set a threshold of $\pm{3}$. Separately, we used the Cook's Distance with a threshold of $3\mu$ to identify high-leverage points that have a disproportionate impact on the estimated coefficients. However, there are too
many points to investigate, and the dimensionality makes it difficult to conduct visual diagnostics. Therefore, we simply removed those points and compared the new fitted results. In essence, we have the normal OLS model, the Outlier-Removed OLS model, and the Outlier and Leverage Points-Removed OLS model.

# Model Result

## Summary Results
<img width="756" height="247" alt="image" src="https://github.com/user-attachments/assets/902f305c-1a5a-4088-8326-5270ff1ba7e5" />

Based on the result, the best baseline model is the Outlier-removed model with the highest adjusted R-squared of 86.07% indicating an enhanced ability to explain the variability in resale prices relative to the other models. Moreover, there is a substantial improvement in AIC/BIC as compared to the original model, which reinforces the point that the identified outlier points should be removed. Though the Leverage model shows comparable results, we will opt for the model that uses more data, as there is little to no difference in performance relative to the scale of house prices as seen in the Train MSE and CV Test MSE.

## Actual vs Predicted
<img width="613" height="417" alt="image" src="https://github.com/user-attachments/assets/99bba849-08dd-49e2-a985-0af9de62546c" />

The points follow a generally linear upward trend, indicating that the model provides satisfactory performance in capturing the overall pricing pattern. However, deviations from the 45-degree reference line reveal the model’s limitation in estimating the value of higher-priced flats. While accuracy remains strong across the mid-range market, targeted feature enhancement or other models may be required to capture the factors associated with luxury flats.

## Residual Diagnostics
<img width="751" height="502" alt="image" src="https://github.com/user-attachments/assets/8fe4a0dc-d954-41fe-be4e-edd0b628bb13" />

The empirical density plot shows that the residual distribution is closely aligned with the fitted normal curve, but there are slight deviations in the tails. Meanwhile, the Q–Q plot further illustrates normality with most points following the theoretical 45-degree line, but deviations are visible at both ends, indicating heavy tails. Nonetheless, there are no alarming deviations from normal, and hence no adjustments are required for the baseline model.

## Final Model
Therefore, our final model is given by the following equation:

<img width="737" height="216" alt="image" src="https://github.com/user-attachments/assets/692e8e60-0ea0-4f27-a7a5-5ed1088824b3" />

# References
Housing & Development Board. (n.d.). Resale Flat Prices [Dataset]. data.gov.sg. https://data.gov.sg/collections/189/view

PropertyGuru. (2023, September 08). Singapore District Map: Defining the CCR, RCR and OCR by the 28 districts. PropertyGuru. https://www.propertyguru.com.sg/property-guides/ccr-ocr-rcr-region-singapore-ura-map-21045

PropertyGuru. (2022, August 16). High Vs Low Floor Unit: Which Is Better in Singapore? (2023). PropertyGuru. https://www.propertyguru.com.sg/property-guides/high-floor-vs-low-floor-unit-which-is-better-45449
