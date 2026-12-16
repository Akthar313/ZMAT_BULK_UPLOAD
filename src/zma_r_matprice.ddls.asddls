@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Material price root veiw'
@Metadata.ignorePropagatedAnnotations: true
define root view entity zma_r_matprice
  as select from zmat_matprice
{
  key material        as Material,
  key plant           as Plant,
      @Semantics.amount.currencyCode: 'Currency'
      price           as Price,
      currency        as Currency,
      @Semantics.user.createdBy: true
      created_by      as CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      created_at      as CreatedAt,
      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at as LastChangedAt
}
