package com.mxw.uifl.controls.marry
{
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.text.TextFormat;
   
   public class MLableInput extends Sprite
   {
      
      private var clable:MLabel;
      
      private var showHeadLable:Boolean;
      
      private var background:DisplayObject;
      
      private var tlable:MLabel;
      
      public function MLableInput(param1:Boolean = true)
      {
         super();
         this.showHeadLable = param1;
         this.background = new MTextInput_background();
         this.background.width = 135;
         this.background.x = 75;
         addChild(this.background);
         if(param1)
         {
            this.tlable = this.cretateLabel(75,0);
         }
         this.clable = this.cretateLabel(110,77);
         this.drawLayer();
      }
      
      protected function cretateLabel(param1:Number, param2:Number, param3:uint = 16777215) : MLabel
      {
         var _loc4_:MLabel = new MGlowLabel();
         _loc4_.adjustContent = false;
         _loc4_.showTip = false;
         var _loc5_:TextFormat = new TextFormat();
         _loc5_.size = 12;
         _loc5_.align = "left";
         _loc5_.color = param3;
         _loc4_.textFormat = _loc5_;
         _loc4_.setSize(param1,20);
         _loc4_.setPosition(param2,0);
         _loc4_.doubleClickEnabled = true;
         addChild(_loc4_);
         return _loc4_;
      }
      
      public function set value(param1:String) : void
      {
         this.clable.text = param1;
         this.drawLayer();
      }
      
      public function set valueAlign(param1:String) : void
      {
         this.clable.align = param1;
      }
      
      public function set valueWidth(param1:int) : void
      {
         this.background.width = param1 + 2;
         this.clable.width = param1;
      }
      
      private function drawLayer() : void
      {
         if(!this.showHeadLable)
         {
            this.clable.width = this.background.width - 4;
            this.background.x = 0;
            this.clable.x = 2;
         }
         else
         {
            this.tlable.width = this.tlable.textWidth + 2;
            this.clable.x = this.tlable.width + 2;
            this.background.x = this.tlable.width;
         }
      }
      
      public function set title(param1:String) : void
      {
         if(this.tlable)
         {
            this.tlable.text = param1;
         }
         this.drawLayer();
      }
      
      public function get value() : String
      {
         return this.clable.text;
      }
      
      public function set type(param1:String) : void
      {
         this.clable.type = param1;
      }
      
      public function set restrict(param1:String) : void
      {
         this.clable.textField.restrict = param1;
      }
   }
}

