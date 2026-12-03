package com.mxw.uifl.controls.cell
{
   import com.mxw.common.API;
   import com.mxw.uifl.base.controls.tips.MToolTipItem;
   import flash.events.MouseEvent;
   
   public class EqpPetWindowCell extends EquipmentWindowCell
   {
      
      public function EqpPetWindowCell()
      {
         super();
      }
      
      override protected function updateToolTip(param1:MouseEvent) : void
      {
         if(value)
         {
            removeToolTip();
            this.showToolTip();
         }
         removeEventListener(MouseEvent.ROLL_OVER,this.updateToolTip);
      }
      
      override public function showToolTip() : void
      {
         var _loc1_:Object = null;
         if(!_isMyself)
         {
            _loc1_ = API.dataCenter.getEquipedItemById(value.id);
         }
         itemTooltip = MToolTipItem.createToolTip(stage,this,value,_loc1_);
      }
      
      public function setCellData(param1:*, param2:Boolean = false) : void
      {
         _isMyself = param2;
         setCellValue(param1);
      }
   }
}

