package com.mxw.uifl.controls.mentoring
{
   import com.mxw.common.API;
   import com.mxw.common.tools.PicTool;
   import com.mxw.uifl.controls.cashShop.CashItemCell;
   import com.mxw.uifl.utils.TraceUtil;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class ReputeShopWindowCell extends CashItemCell
   {
      
      public function ReputeShopWindowCell()
      {
         super();
      }
      
      private function onClick(param1:MouseEvent) : void
      {
         TraceUtil.debugTrace("----------------");
      }
      
      override protected function buyBtnClick(param1:Event) : void
      {
         API.client.Tutor_requestBuyExp(_data.id);
      }
      
      override public function set data(param1:Object) : void
      {
         removeData();
         _data = param1;
         if(param1)
         {
            icon = PicTool.getItemPic(param1.id,PicTool.ICON);
            icon.x = icon.y = 3;
            itemIcon.addChild(icon);
            itemNameText.text = _data.name;
            intrinsicPriceText.htmlText = "所需声望：" + _data.fame;
            itemInfo.htmlText = _data.desc;
            itemInfo.height = itemInfo.textHeight + 5;
            iteminfoBox.y = itemInfo.numLines > 3 ? 0 : height - itemInfo.height >> 1;
            iteminfoBox.invalidateLayout();
            iconCash.visible = iconBand.visible = false;
            saleLabel.visible = false;
            salePriceText.visible = false;
            buyBtn.enabled = true;
         }
      }
   }
}

