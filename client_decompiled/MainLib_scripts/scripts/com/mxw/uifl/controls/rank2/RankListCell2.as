package com.mxw.uifl.controls.rank2
{
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import flash.text.TextFormat;
   
   public class RankListCell2 extends Sprite
   {
      
      private var selectedBg:Sprite;
      
      private var rankNameText:MLabel;
      
      private var bg:Sprite;
      
      private var rankNumText:MLabel;
      
      public var data:Object;
      
      private var rankIdText:MLabel;
      
      private var mouseOverBg:Sprite;
      
      public function RankListCell2()
      {
         super();
         this.createUI();
      }
      
      public function set overVisible(param1:Boolean) : void
      {
         this.mouseOverBg.visible = param1;
      }
      
      public function setData(param1:Object, param2:int) : void
      {
         this.data = param1;
         this.rankIdText.text = param2 + "";
         this.rankNameText.text = param1.name;
         this.rankNumText.text = param1.value;
         if(param2 == 1)
         {
            this.setCellColor(UIConfig.UI_RED);
         }
         else if(param2 == 2)
         {
            this.setCellColor(UIConfig.UI_GREEN);
         }
         else if(param2 == 3)
         {
            this.setCellColor(UIConfig.UI_BLUE);
         }
         else
         {
            this.setCellColor(UIConfig.UI_WHITE);
         }
      }
      
      private function createUI() : void
      {
         var _loc1_:Class = ApplicationDomain.currentDomain.getDefinition("UISwf_RankWindow_RankListBg") as Class;
         if(_loc1_)
         {
            this.bg = new _loc1_() as Sprite;
            this.bg.width = 230;
            this.bg.height = 25;
            this.bg.visible = false;
            addChildAt(this.bg,0);
         }
         var _loc2_:Number = 0;
         this.rankIdText = this.cretateLabel(40,_loc2_);
         this.rankIdText.text = "--";
         _loc2_ += this.rankIdText.width;
         this.rankNameText = this.cretateLabel(95,_loc2_);
         this.rankNameText.text = "--";
         _loc2_ += this.rankNameText.width;
         this.rankNumText = this.cretateLabel(90,_loc2_);
         this.rankNumText.text = "--";
         this.selectedBg = new MSelected_background1();
         this.selectedBg.width = 230;
         this.selectedBg.height = 23;
         addChild(this.selectedBg);
         this.mouseOverBg = new MSelected_background1();
         this.mouseOverBg.width = 230;
         this.mouseOverBg.height = 23;
         addChild(this.mouseOverBg);
         this.selectedBg.visible = this.mouseOverBg.visible = false;
      }
      
      public function set selected(param1:Boolean) : void
      {
         this.selectedBg.visible = param1;
      }
      
      public function set outVisible(param1:Boolean) : void
      {
         this.mouseOverBg.visible = param1;
      }
      
      private function cretateLabel(param1:Number, param2:Number, param3:uint = 16777215) : MLabel
      {
         var _loc4_:MLabel = new MGlowLabel();
         _loc4_.adjustContent = false;
         _loc4_.showTip = false;
         var _loc5_:TextFormat = new TextFormat();
         _loc5_.size = 12;
         _loc5_.align = "center";
         _loc5_.color = param3;
         _loc4_.textFormat = _loc5_;
         _loc4_.setSize(param1,20);
         _loc4_.setPosition(param2,2);
         _loc4_.doubleClickEnabled = true;
         addChild(_loc4_);
         return _loc4_;
      }
      
      public function set bgVisible(param1:Boolean) : void
      {
         this.bg.visible = param1;
      }
      
      public function removeData() : void
      {
         this.rankIdText.text = this.rankNameText.text = this.rankNumText.text = "";
         this.selected = false;
      }
      
      private function setCellColor(param1:uint) : void
      {
         this.rankIdText.color = this.rankNameText.color = this.rankNumText.color = param1;
      }
   }
}

