@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Material Price Upload Log'
@Metadata.ignorePropagatedAnnotations: false
@Metadata.allowExtensions: true
define view entity ZMA_C_UPLOADLOG
as projection on ZMA_R_UPLOADLOG
{
    key UploadId,
    key RowNumber,
    Material,
    Plant,
    Price,
    Currency,
    Status,
    Message,
    /* Associations */
    _Upload : redirected to parent ZMA_C_UPLOAD
}
