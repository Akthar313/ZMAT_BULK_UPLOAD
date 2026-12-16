@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Upload Request'
@Metadata.ignorePropagatedAnnotations: false
@Metadata.allowExtensions: true
define root view entity ZMA_C_UPLOAD
  provider contract transactional_query
  as projection on ZMA_R_UPLOAD
{
  key UploadId,
      FileName,
      MimeType,
      FileContent,
      Status,
      TotalRows,
      SuccessRows,
      ErrorRows,
      CreatedBy,
      CreatedAt,
      LastChangedAt,
      
      _UploadLog : redirected to composition child ZMA_C_UPLOADLOG
}
