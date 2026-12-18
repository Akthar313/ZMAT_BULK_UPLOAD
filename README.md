# RAP V2-Based Material Price Bulk Upload Application

A SAP ABAP RESTful Application Programming Model (RAP) V2 application for uploading and processing material price data in bulk using Excel files.

The application allows users to upload an Excel spreadsheet containing material pricing information, validate the uploaded records, process valid entries, and monitor the processing results through a detailed upload log.

This project demonstrates the implementation of a practical bulk-upload solution using modern ABAP, RAP, Fiori Elements, and SAP's XCO XLSX library.

<img width="956" height="374" alt="image" src="https://github.com/user-attachments/assets/611160e8-5ca6-4306-a484-4248f13769c7" />
---

## 1. Project Overview

In traditional SAP applications, bulk data uploads are often implemented using custom ABAP reports, Excel file handling, and BAPI-based processing.

This project demonstrates how the same business requirement can be implemented using the **ABAP RESTful Application Programming Model (RAP)**.

Users can:

- Upload an Excel file containing material price information.
- Process the uploaded spreadsheet through a RAP action.
- Create new material price records or update existing records.
- Validate individual spreadsheet entries.
- Track successful and failed records.
- View detailed processing logs.
- Prevent accidental reprocessing of completed uploads.

## 2. Technology Stack

| Technology | Implementation |
|---|---|
| SAP ABAP | ABAP 7.5+ syntax |
| Application Architecture | ABAP RESTful Application Programming Model |
| User Interface | SAP Fiori Elements |
| Service | OData |
| Excel Processing | XCO XLSX Library |
| Data Persistence | ABAP Dictionary Tables |
| Business Logic | RAP Behavior Implementation |
| Data Operations | Entity Manipulation Language (EML) |
| UI Metadata | CDS Metadata Extensions |

## 3. Application Screenshots

### 3.1 Upload Management Screen

The main screen displays the available upload records and their processing status.

<img width="956" height="374" alt="image" src="https://github.com/user-attachments/assets/611160e8-5ca6-4306-a484-4248f13769c7" />

### 3.2 Excel File Upload

Users upload an Excel spreadsheet containing material pricing information.

<img width="532" height="301" alt="image" src="https://github.com/user-attachments/assets/6f629e95-d847-4c3b-a2c5-4989b8104819" />


### 3.3 Upload Processing

The `ProcessUpload` action reads the uploaded Excel file, extracts the spreadsheet data, validates the records, and processes the material prices.

<img width="1044" height="589" alt="image" src="https://github.com/user-attachments/assets/02ba035a-2edb-407e-a72e-3c493cecee45" />


### 3.4 Upload Processing Logs

The application maintains detailed logs for individual spreadsheet records, allowing users to identify successful and failed entries.

<img width="536" height="142" alt="image" src="https://github.com/user-attachments/assets/a77ac1ac-dffb-469e-a9fb-279db03b5ca3" />

### 3.5 Material Price Records

Successfully processed material price records are persisted in the material price table and can be viewed through the application.

<img width="533" height="190" alt="image" src="https://github.com/user-attachments/assets/bcc1b003-cae2-49ff-9aff-0f859242202a" />

---

## 4. Excel Template

The application expects an Excel spreadsheet with the following column structure.

**Sheet:** `Sheet1`

<img width="223" height="96" alt="image" src="https://github.com/user-attachments/assets/46a36a49-94e7-49a9-8200-1cc77fa6f14d" />

---

## 5. Application Architecture

The application is developed using separate RAP business objects for upload management, material price maintenance, and upload logging.

### Main Business Objects

**1. Upload Management**

- Root CDS Entity: `ZMA_R_UPLOAD`
- Projection CDS Entity: `ZMA_C_UPLOAD`
- Behavior Implementation: `ZBP_MA_R_UPLOAD`
- Alias: `upload_i`
- Database Table: `ZMAT_UPLOAD`

Responsible for:
- Managing uploaded Excel files.
- Storing file content and metadata.
- Executing the `ProcessUpload` action.
- Maintaining upload processing status and summary counters.

**2. Material Price Management**

- Root CDS Entity: `ZMA_R_MATPRICE`
- Projection CDS Entity: `ZMA_C_MATPRICE`
- Behavior Implementation: `ZBP_MA_R_MATPRICE`
- Alias: `matprice_i`
- Database Table: `ZMAT_MATPRICE`

Responsible for:
- Maintaining material price records.
- Supporting creation of new records.
- Updating existing records based on the material and plant combination.

**3. Upload Log Management**

- Root CDS Entity: `ZMA_R_UPLOADLOG`
- Projection CDS Entity: `ZMA_C_UPLOADLOG`
- Associated with the upload business object through composition.

Responsible for:
- Maintaining individual record processing results.
- Recording successful and failed entries.
- Providing visibility into processing errors.

### Simplified Processing Flow

```text
       SAP Fiori Elements UI
                |
                v
       Upload Management BO
                |
                v
         ProcessUpload
             Action
                |
                v
        XCO XLSX Library
                |
                v
       Read Excel Spreadsheet
                |
                v
        Validate Excel Rows
                |
                v
       RAP EML Operations
                |
          +-----+-----+
          |           |
          v           v
    Material Price   Upload Logs
       Records
          |           |
          +-----+-----+
                |
                v
       Update Upload Status
                |
                v
        Display Results
```

---

## 6. Key RAP Concepts Implemented

This project demonstrates several important RAP concepts through a practical business scenario.

| RAP Concept | Application |
|---|---|
| Root and Projection CDS | Separate data model and consumption model |
| Managed RAP | Business object data persistence |
| Behavior Definitions | Define operations and business capabilities |
| Behavior Implementation | Implement upload processing logic |
| RAP Actions | `ProcessUpload` |
| EML | Read, create, and update RAP entities |
| Compositions | Upload-to-UploadLog relationship |
| Associations | Navigate between related entities |
| Feature Control | Enable/disable actions and editing dynamically |
| Side Effects | Refresh dependent UI data after processing |
| UI Annotations | Configure Fiori Elements presentation |
| Large Object Handling | Store uploaded Excel file content |
| OData Service Binding | Expose RAP business objects to the UI |

---

## 7. Excel Processing Implementation

The Excel processing functionality uses SAP's XCO XLSX library.

The processing action performs the following operations:

1. Reads the selected upload record using RAP EML.
2. Retrieves the uploaded file content.
3. Reads the Excel workbook using XCO XLSX functionality.
4. Extracts the spreadsheet rows.
5. Maps the Excel columns to the material price structure.
6. Validates the extracted data.
7. Creates or updates material price records using EML.
8. Generates individual upload log entries.
9. Updates the upload summary and processing status.

### Create or Update Logic

The application supports both scenarios:

- If a material and plant combination does not exist, a new material price record is created.
- If the material and plant combination already exists, the existing record is updated.

This avoids duplicate records for the same material and plant combination.

---

## 8. Processing Status Management

The application maintains the following upload statuses:

| Status | Description |
|---|---|
| COMPLETED | All records processed successfully |
| COMPLETED_WITH_ERROR | Processing completed with one or more record errors |
| FAILED | Upload processing failed |

The upload record also maintains summary information:

- Total Rows
- Success Rows
- Error Rows

These counters provide an overview of the processing results without requiring users to inspect every individual log entry.

---

## 9. Dynamic Feature Control

RAP instance feature control is implemented to control the available operations based on the upload status.

Examples:

- Processing is disabled when the uploaded file is missing.
- Processing is disabled after successful completion.
- Editing and file replacement are restricted once an upload is completed.
- Completed upload records cannot be accidentally processed again.

This ensures better data consistency and prevents unintended user actions.

---

## 10. Upload Logging

The upload log is implemented as a child entity of the upload business object using RAP composition.

Each upload can have multiple associated log entries.

The log provides record-level processing information, making it easier to identify which spreadsheet rows were processed successfully and which encountered errors.

The composition-based design also allows the logs to be displayed directly within the upload application.

---

## 11. Project Objectives

The main objectives of this project are:

- Demonstrate a real-world bulk data upload scenario using RAP.
- Implement Excel processing using the XCO XLSX library.
- Understand RAP actions and EML operations.
- Implement parent-child relationships using compositions.
- Handle create and update scenarios through RAP.
- Implement dynamic feature control.
- Maintain processing logs and summary information.
- Build a Fiori Elements application using CDS annotations.

## 12. Future Enhancements

Potential enhancements for future versions include:

- Downloadable Excel upload template.
- Improved upload screen with automatic filename handling.
- Enhanced validation messages with Excel row references.
- Downloadable error report containing failed records.
- Additional Excel format and structure validations.
- Support for larger Excel files and optimized processing.

---

## 13. Disclaimer

This is a hands-on SAP ABAP RAP learning project developed to demonstrate modern ABAP development practices through a practical enterprise business scenario.

The application is intended as a demonstration of RAP architecture, Excel integration, business object processing, and Fiori Elements UI development.

---

## Author

**SAP ABAP RAP V2 – Material Price Bulk Upload Application**

Built using modern ABAP and the SAP RESTful Application Programming V2 Model.
