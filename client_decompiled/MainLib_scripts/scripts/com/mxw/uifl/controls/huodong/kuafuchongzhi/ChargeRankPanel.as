package com.mxw.uifl.controls.huodong.kuafuchongzhi
{
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MUIComponent;
   import flash.display.DisplayObject;
   
   public class ChargeRankPanel extends MUIComponent
   {
      
      private var _prizeLabel:MGlowLabel;
      
      private var _jifenLabel:MGlowLabel;
      
      private var _paneSkin:DisplayObject;
      
      private var _rankLabel:MGlowLabel;
      
      private var _nameLabel:MGlowLabel;
      
      private var _serverLabel:MGlowLabel;
      
      private var _cells:Array;
      
      public function ChargeRankPanel()
      {
         super();
      }
      
      private function removeCells() : void
      {
         var _loc1_:ChargeRankCell = null;
         for each(_loc1_ in this._cells)
         {
            _loc1_.destroy();
         }
      }
      
      public function updateView(param1:Array) : void
      {
         var _loc3_:ChargeRankCell = null;
         this.removeCells();
         this._cells = [];
         var _loc2_:int = 0;
         while(_loc2_ < param1.length)
         {
            _loc3_ = new ChargeRankCell();
            _loc3_.updateView(param1[_loc2_]);
            _loc3_.y = 50 * _loc2_ + 27;
            _loc3_.x = this._paneSkin.x + 2;
            addChild(_loc3_);
            this._cells.push(_loc3_);
            _loc2_++;
         }
      }
      
      private function getMGlowLabel(param1:String, param2:Number, param3:Number) : MGlowLabel
      {
         var _loc4_:MGlowLabel = new MGlowLabel();
         _loc4_.adjustContent = false;
         _loc4_.setSize(param2,param3);
         _loc4_.align = "center";
         _loc4_.color = UIConfig.UI_QIAN_ZONG_SE;
         _loc4_.text = param1;
         return _loc4_;
      }
      
      override protected function createChildren() : void
      {
         setSize(805,330);
         this._paneSkin = new MPane_background();
         this._paneSkin.width = _width;
         this._paneSkin.height = _height;
         addChild(this._paneSkin);
         var _loc1_:Array = LangUtil.get("CHARGERANK_TAB_TITLE").split("#");
         this._rankLabel = this.getMGlowLabel(_loc1_[0],80,30);
         this._rankLabel.setPosition(0,UIConfig.BORDER_GAP);
         addChild(this._rankLabel);
         this._jifenLabel = this.getMGlowLabel(_loc1_[1],80,30);
         this._jifenLabel.setPosition(this._rankLabel.x + this._rankLabel.width,UIConfig.BORDER_GAP);
         addChild(this._jifenLabel);
         this._nameLabel = this.getMGlowLabel(_loc1_[2],110,30);
         this._nameLabel.setPosition(this._jifenLabel.x + this._jifenLabel.width,UIConfig.BORDER_GAP);
         addChild(this._nameLabel);
         this._serverLabel = this.getMGlowLabel(_loc1_[3],110,30);
         this._serverLabel.setPosition(this._nameLabel.x + this._nameLabel.width,UIConfig.BORDER_GAP);
         addChild(this._serverLabel);
         this._prizeLabel = this.getMGlowLabel(_loc1_[4],410,30);
         this._prizeLabel.setPosition(this._serverLabel.x + this._serverLabel.width,UIConfig.BORDER_GAP);
         addChild(this._prizeLabel);
      }
      
      public function destroy() : void
      {
         this.removeCells();
         while(this.numChildren > 0)
         {
            removeChildAt(0);
         }
      }
   }
}

