package com.mxw.uifl.controls.marry
{
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.controls.component.CommonItemRenderer;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   
   public class MarryHongBaoCell extends CommonItemRenderer
   {
      
      public var levelText:MLabel;
      
      public var nameText:MLabel;
      
      public var hongBaoText:MLabel;
      
      public function MarryHongBaoCell()
      {
         var _loc2_:Sprite = null;
         var _loc1_:DisplayObject = new MTextInput_background();
         _loc1_.x = 175;
         _loc1_.y = 0;
         _loc1_.width = 95;
         addChild(_loc1_);
         _loc2_ = new MIconGoldCoinF();
         _loc2_.x = 177;
         _loc2_.y = 2;
         addChild(_loc2_);
         super(300,21);
         this.nameText = cretateLabel(115,0);
         this.levelText = cretateLabel(40,115);
         this.hongBaoText = cretateLabel(175,95);
         this.hongBaoText.align = "right";
         this.swapChildren(_background,_loc1_);
      }
      
      override public function set data(param1:Object) : void
      {
         _data = param1;
         this.nameText.text = param1.binKeName;
         this.levelText.text = param1.level;
         this.hongBaoText.text = param1.money;
      }
   }
}

