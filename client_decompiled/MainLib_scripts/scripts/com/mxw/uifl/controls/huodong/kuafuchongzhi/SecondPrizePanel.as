package com.mxw.uifl.controls.huodong.kuafuchongzhi
{
   import com.mxw.common.tools.LangUtil;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.controls.TextArea2;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   
   public class SecondPrizePanel extends MUIComponent
   {
      
      private var _bg:Sprite;
      
      private var _image:Sprite;
      
      private var _info:TextArea2;
      
      public function SecondPrizePanel()
      {
         super();
      }
      
      public function destroy() : void
      {
         while(this.numChildren > 0)
         {
            removeChildAt(0);
         }
      }
      
      override protected function createChildren() : void
      {
         setSize(805,330);
         var _loc1_:Class = ApplicationDomain.currentDomain.getDefinition("UISwf_KuaFuCharge_prizeBg") as Class;
         this._bg = new _loc1_();
         this._bg.x = (_width - this._bg.width) / 2;
         this._bg.y = -3;
         addChild(this._bg);
         var _loc2_:Class = ApplicationDomain.currentDomain.getDefinition("UISwf_KuaFuCharge_secondPrize") as Class;
         this._image = new _loc2_();
         this._image.x = 100;
         this._image.y = 10;
         addChild(this._image);
         this._info = new TextArea2();
         this._info.adjustContent = false;
         this._info.hasGlow = true;
         this._info.paddingH = 4;
         this._info.leading = 8;
         this._info.htmlText = LangUtil.get("KUAFUCHARGE_PRIZE_SECOND_INFO");
         this._info.setSize(270,225);
         this._info.setPosition(432,90);
         addChild(this._info);
      }
   }
}

