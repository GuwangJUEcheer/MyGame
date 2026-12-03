package com.mxw.uifl.experience
{
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   
   public class InputWithBg extends Sprite
   {
      
      private var _label1:MLabel;
      
      private var _bg:DisplayObject;
      
      private var _label2:MLabel;
      
      private var _label3:MLabel;
      
      public function InputWithBg(param1:int, param2:int)
      {
         super();
         this._bg = new MTextInput_background();
         this._bg.width = param1;
         this._bg.height = param2;
         this.addChild(this._bg);
         this._label1 = BaseUtil.getLabel("");
         this._label1.adjustContent = false;
         this._label1.width = 112;
         this._label1.align = "center";
         this._label1.setPosition(1,0);
         addChild(this._label1);
         this._label2 = BaseUtil.getLabel("");
         this._label2.adjustContent = false;
         this._label2.width = 76;
         this._label2.align = "center";
         this._label2.setPosition(115,0);
         addChild(this._label2);
         this._label3 = BaseUtil.getLabel("");
         this._label3.adjustContent = false;
         this._label3.width = 54;
         this._label3.align = "center";
         this._label3.setPosition(192,0);
         addChild(this._label3);
      }
      
      public function setText(param1:String) : void
      {
         var _loc2_:Array = param1.split(",");
         this._label1.text = _loc2_[0];
         this._label2.text = _loc2_[1];
         this._label3.text = _loc2_[2];
      }
      
      public function hideBg() : void
      {
         this._bg.visible = false;
      }
   }
}

