package com.mxw.uifl.controls.rank2
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.tips.MToolTipItem;
   import com.mxw.uifl.controls.cell.EquipmentWindowCell;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFormat;
   
   public class RankPetPaneCell2 extends EquipmentWindowCell
   {
      
      private var cellBg:Sprite;
      
      public function RankPetPaneCell2()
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
      
      private function format() : TextFormat
      {
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.font = CN.COMMON_FONT;
         _loc1_.color = UIConfig.UI_ORANGE;
         _loc1_.size = 12;
         _loc1_.align = "center";
         return _loc1_;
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

