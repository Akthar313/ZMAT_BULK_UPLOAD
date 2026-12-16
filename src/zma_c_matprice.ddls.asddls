@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Material price consumption view'
@Metadata.ignorePropagatedAnnotations: false
@Metadata.allowExtensions: true
define root view entity zma_c_matprice
  provider contract transactional_query
  as projection on zma_r_matprice
{
  key Material,
  key Plant,
      Price,
      Currency,
      CreatedBy,
      CreatedAt,
      LastChangedAt
}
