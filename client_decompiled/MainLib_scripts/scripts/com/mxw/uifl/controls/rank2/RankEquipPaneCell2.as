package com.mxw.uifl.controls.rank2
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.ItemType;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.item.IItem;
   import com.mxw.uifl.base.controls.tips.MToolTipItem;
   import com.mxw.uifl.controls.cell.EquipmentWindowCell;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFormat;
   
   public class RankEquipPaneCell2 extends EquipmentWindowCell
   {
      
      private var cellBg:Sprite;
      
      public function RankEquipPaneCell2()
      {
         this.initUI();
         super();
      }
      
      private function initUI() : void
      {
         this.cellBg = new UISwfMovieClipAgent("UISwf_RankWindow_EquipCell",true).mcIgnoreLoading;
         addChild(this.cellBg);
         equipNameText = new TextField();
         equipNameText.width = this.cellBg.width;
         equipNameText.height = 20;
         equipNameText.y = 13;
         equipNameText.defaultTextFormat = this.format();
         addChild(equipNameText);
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
      
      override protected function updateToolTip(param1:MouseEvent) : void
      {
         var _loc2_:IItem = null;
         var _loc3_:ItemData = null;
         var _loc4_:Object = null;
         if(value)
         {
            if(_isMyself)
            {
               _loc2_ = API.dataCenter.getItemBySlot(value.position,ItemType.EQUIPPED);
               if(_loc2_)
               {
                  _loc3_ = ItemFactory.IItem2ItemData(_loc2_);
                  value = _loc3_;
                  removeToolTip();
                  this.showToolTip();
               }
            }
            else
            {
               _loc4_ = API.dataCenter.getItemByOtherSlot(value.position,1);
               if(_loc4_)
               {
                  value = _loc4_;
                  removeToolTip();
                  this.showToolTip();
               }
            }
         }
         removeEventListener(MouseEvent.ROLL_OVER,this.updateToolTip);
      }
      
      public function setCellData(param1:*, param2:Boolean = false) : void
      {
         _isMyself = param2;
         setCellValue(param1);
      }
      
      private function format() : TextFormat
      {
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.font = CN.COMMON_FONT;
         _loc1_.color = UIConfig.UI_ORANGE;
         _loc1_.size = 12;
         _loc1_.align = "center";
         return _loc1_;
      }
   }
}

