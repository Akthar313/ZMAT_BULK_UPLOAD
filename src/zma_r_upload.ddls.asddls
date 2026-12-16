@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Upload Request'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZMA_R_UPLOAD
  as select from zmat_upload
  composition [0..*] of ZMA_R_UPLOADLOG as _UploadLog
{
  key upload_id       as UploadId,
      file_name       as FileName,
      @Semantics.mimeType: true
      mime_type       as MimeType,
      @Semantics.largeObject: {
      mimeType: 'MimeType',
      fileName: 'FileName',
      acceptableMimeTypes: [ 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet' ],
      contentDispositionPreference: #ATTACHMENT
      }
      file_content    as FileContent,
      status          as Status,
      total_rows      as TotalRows,
      success_rows    as SuccessRows,
      error_rows      as ErrorRows,
      @Semantics.user.createdBy: true
      created_by      as CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      created_at      as CreatedAt,
      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at as LastChangedAt,

      _UploadLog
}
