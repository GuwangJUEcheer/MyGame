package com.mxw.uifl.controls.huodong.kuafuchongzhi
{
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MUIComponent;
   import flash.display.DisplayObject;
   
   public class PrizeLingQuPanel extends MUIComponent
   {
      
      private var _cells:Array;
      
      private var _paneSkin:DisplayObject;
      
      public function PrizeLingQuPanel()
      {
         super();
      }
      
      public function destroy() : void
      {
         var _loc1_:PrizeCell = null;
         for each(_loc1_ in this._cells)
         {
            _loc1_.destroy();
            removeChild(_loc1_);
         }
      }
      
      override protected function createChildren() : void
      {
         setSize(805,330);
         this._paneSkin = new MPane_background();
         this._paneSkin.width = _width;
         this._paneSkin.height = _height;
         addChild(this._paneSkin);
      }
      
      public function updateView(param1:Array, param2:Array, param3:Array, param4:Array) : void
      {
         var _loc5_:PrizeCell = null;
         var _loc6_:PrizeCell = null;
         var _loc7_:PrizeCell = null;
         this._cells = [];
         _loc5_ = new PrizeCell();
         _loc5_.showItemView(1,param1);
         _loc5_.setInfo(LangUtil.get("PRIZE_12_TXT"),LangUtil.get("PRIZE_ZD_DESC"));
         _loc5_.setSize(225,140);
         _loc5_.x = this._paneSkin.x + UIConfig.BORDER_GAP;
         _loc5_.y = this._paneSkin.y + UIConfig.BORDER_GAP;
         addChild(_loc5_);
         this._cells.push(_loc5_);
         _loc6_ = new PrizeCell();
         _loc6_.showItemView(2,param2);
         _loc6_.setInfo(LangUtil.get("PRIZE_21_TXT"),LangUtil.get("PRIZE_ZD_DESC"));
         _loc6_.setSize(225,140);
         _loc6_.x = _loc5_.x;
         _loc6_.y = _loc5_.y + 160;
         addChild(_loc6_);
         this._cells.push(_loc6_);
         _loc7_ = new PrizeCell();
         _loc7_.showItemView(3,param3);
         _loc7_.setInfo(LangUtil.get("PRIZE_FINAL_TXT"),LangUtil.get("PRIZE_FINAL_DESC"));
         _loc7_.setSize(340,300);
         _loc7_.x = _loc5_.x + 225 + 3;
         _loc7_.y = _loc5_.y;
         addChild(_loc7_);
         this._cells.push(_loc7_);
         var _loc8_:PrizeCell = new PrizeCell();
         _loc8_.showItemView(4,param4);
         _loc8_.setInfo(LangUtil.get("PRIZE_JIFEN_TXT"),LangUtil.get("PRIZE_JIFEN_DESC"));
         _loc8_.setSize(225,300);
         _loc8_.x = _loc7_.x + 340 + 3;
         _loc8_.y = _loc5_.y;
         addChild(_loc8_);
         this._cells.push(_loc8_);
      }
   }
}

