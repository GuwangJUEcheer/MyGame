package com.mxw.uifl.controls.huodong.kuafuchongzhi
{
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.controls.component.LeafBorder;
   import fl.containers.ScrollPane;
   import flash.display.DisplayObject;
   
   public class RuleExplainPanel extends MUIComponent
   {
      
      private var _prizeLabel:MGlowLabel;
      
      private var _scrollPane:ScrollPane;
      
      private var _paneSkin:DisplayObject;
      
      private var _rankLabel:MGlowLabel;
      
      private var _rulePrizeContainer:RulePrizeContainer;
      
      private var _ruleTxt:TextArea2;
      
      private var _zhengDianLabel:MGlowLabel;
      
      private var _rule:LeafBorder;
      
      public function RuleExplainPanel()
      {
         super();
      }
      
      private function ruleLayout(param1:int, param2:int) : void
      {
         this._rule.setSize(param1,param2);
         this._ruleTxt.setSize(param1 - 2 * UIConfig.CONTENT_GAP,param2 - UIConfig.CONTENT_GAP);
         this._ruleTxt.setPosition(UIConfig.CONTENT_GAP,this._rule.y + UIConfig.BORDER_GAP);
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
      
      public function destroy() : void
      {
         if(this._rulePrizeContainer)
         {
            this._rulePrizeContainer.destroy();
         }
         while(this.numChildren > 0)
         {
            removeChildAt(0);
         }
      }
      
      override protected function createChildren() : void
      {
         setSize(805,330);
         this._rule = new LeafBorder(0);
         this._rule.labelText = LangUtil.get("KUAFUCHARGE_DETAIL_RULE");
         this._rule.y = 20;
         addChild(this._rule);
         this._ruleTxt = new TextArea2();
         this._ruleTxt.adjustContent = false;
         this._ruleTxt.hasGlow = true;
         this._ruleTxt.paddingH = 0;
         this._ruleTxt.leading = 4;
         this._ruleTxt.htmlText = LangUtil.get("KUAFUCHARGE_RULE_CONTENT");
         addChild(this._ruleTxt);
         this.ruleLayout(225,310);
         this._paneSkin = new MPane_background();
         this._paneSkin.width = 577;
         this._paneSkin.height = 330;
         this._paneSkin.x = this._rule.x + this._rule.width + 2;
         addChild(this._paneSkin);
         var _loc1_:Array = LangUtil.get("KUAFUCHARGE_RULE_TAB_TITLE").split("#");
         this._rankLabel = this.getMGlowLabel(_loc1_[0],80,25);
         this._rankLabel.setPosition(this._paneSkin.x,UIConfig.BORDER_GAP);
         addChild(this._rankLabel);
         this._prizeLabel = this.getMGlowLabel(_loc1_[1],370,25);
         this._prizeLabel.setPosition(this._rankLabel.x + this._rankLabel.width,UIConfig.BORDER_GAP);
         addChild(this._prizeLabel);
         this._zhengDianLabel = this.getMGlowLabel(_loc1_[2],120,25);
         this._zhengDianLabel.setPosition(this._prizeLabel.x + this._prizeLabel.width,UIConfig.BORDER_GAP);
         addChild(this._zhengDianLabel);
         this._scrollPane = new ScrollPane();
         this._scrollPane.move(this._paneSkin.x,this._paneSkin.y + 25);
         this._scrollPane.setSize(this._paneSkin.width - 10,this._paneSkin.height - this._zhengDianLabel.height - 5);
         addChild(this._scrollPane);
         this._scrollPane.horizontalScrollPolicy = "off";
         if(!this._rulePrizeContainer)
         {
            this._rulePrizeContainer = new RulePrizeContainer();
         }
         this._scrollPane.source = this._rulePrizeContainer;
      }
   }
}

