package com.mxw.uifl.controls.huodong.chunjiehuodong
{
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import flash.display.Sprite;
   
   public class KillSheCell extends Sprite
   {
      
      private var _rankLabel:MGlowLabel;
      
      private var _nameLabel:MGlowLabel;
      
      private var _killCnt:MGlowLabel;
      
      public function KillSheCell()
      {
         var _loc1_:int = 0;
         super();
         _loc1_ = 20;
         this._rankLabel = new MGlowLabel();
         this._rankLabel.adjustContent = false;
         this._rankLabel.setSize(40,_loc1_);
         this._rankLabel.setPosition(0,0);
         addChild(this._rankLabel);
         this._nameLabel = new MGlowLabel();
         this._nameLabel.adjustContent = false;
         this._nameLabel.setSize(101,_loc1_);
         this._nameLabel.setPosition(this._rankLabel.x + this._rankLabel.width,0);
         addChild(this._nameLabel);
         this._killCnt = new MGlowLabel();
         this._killCnt.adjustContent = false;
         this._killCnt.setSize(70,_loc1_);
         this._killCnt.setPosition(this._nameLabel.x + this._nameLabel.width,0);
         addChild(this._killCnt);
         this._rankLabel.color = this._nameLabel.color = UIConfig.UI_WHITE;
         this._killCnt.color = UIConfig.UI_GREEN;
         this._rankLabel.align = this._nameLabel.align = this._killCnt.align = "center";
      }
      
      public function destroy() : void
      {
         while(this.numChildren > 0)
         {
            removeChildAt(0);
         }
      }
      
      public function updateInfo(param1:int, param2:String, param3:int) : void
      {
         this._rankLabel.text = param1.toString();
         this._nameLabel.text = param2;
         this._killCnt.text = param3.toString();
      }
   }
}

