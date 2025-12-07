import pandas as pd
import mysql.connector

# ----------------------------
# 1️⃣ Load CSV file
# ----------------------------
csv_file = r"C:\Users\VANSHIKA\Downloads\Public_Libraries.csv"
df = pd.read_csv(csv_file)

# ----------------------------
# 2️⃣ Connect to MySQL
# ----------------------------
conn = mysql.connector.connect(
    host="localhost",        # your MySQL host
    user="root",             # your MySQL username
    password="vanshika@2005",# your MySQL password
    database="PublicLibraryDB"
)

cursor = conn.cursor()

# ----------------------------
# 3️⃣ Insert data into libraries table
# ----------------------------
for _, row in df.iterrows():
    cursor.execute("""
        INSERT INTO libraries (
            FiscalYear, LibraryName, County, AENGLC_Rank, PopulationServiceArea,
            TotalLibraryVisits, VisitsPerCapita, RegisteredBorrowers, PercentResidentsCard,
            ReferenceQuestions, ReferencePerCapita, TotalCirculation, CirculationPerCapita,
            TotalPrograms, TotalAttendance, AttendancePerCapita, InternetUse, TotalCollection,
            CollectionPerCapita, OperatingIncome, OperatingIncomePerCapita, TaxAppropriation,
            TaxPerCapita, MaterialExpenditure, SalaryExpenditure, OperatingExpenditure,
            OperatingExpenditurePerCapita
        ) VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
    """, tuple(row))

# Commit changes and close connection
conn.commit()
cursor.close()
conn.close()

print("✅ CSV data successfully inserted into MySQL!")
