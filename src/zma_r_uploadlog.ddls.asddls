@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Material Price Upload Log'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZMA_R_UPLOADLOG
 as select from zmat_uploadlog
 association to parent ZMA_R_UPLOAD as _Upload
  on $projection.UploadId = _Upload.UploadId
{
    key upload_id as UploadId,
    key row_number as RowNumber,
    material as Material,
    plant as Plant,
    @Semantics.amount.currencyCode: 'Currency'
    price as Price,
    currency as Currency,
    status as Status,
    message as Message,
    
    _Upload
}
