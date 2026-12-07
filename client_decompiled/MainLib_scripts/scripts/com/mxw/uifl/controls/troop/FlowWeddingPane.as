package com.mxw.uifl.controls.troop
{
   import com.mxw.common.tools.LangUtil;
   import com.mxw.uifl.base.controls.Box;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.Sprite;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   
   public class FlowWeddingPane extends MWindow
   {
      
      private var desc_1:TextField;
      
      private var background2:Sprite;
      
      private var background3:Sprite;
      
      private var flowTf:MLabel;
      
      private var desc_2:TextField;
      
      private var desc_2_box:Box;
      
      private var desc_1_box:Box;
      
      private var hunhou_shenghuoTf:MLabel;
      
      public function FlowWeddingPane()
      {
         super();
         this.creanteUi();
         this.dolayout();
      }
      
      override public function get width() : Number
      {
         return 368;
      }
      
      private function creanteUi() : void
      {
         var _loc1_:TextFormat = null;
         this.background2 = new MPane_background();
         this.background2.width = 363;
         this.background2.height = 120;
         addChild(this.background2);
         this.background3 = new MPane_background();
         this.background3.width = this.background2.width;
         this.background3.height = 203;
         addChild(this.background3);
         this.flowTf = BaseUtil.getLabel("",16748800,true);
         this.flowTf.adjustContent = false;
         this.flowTf.align = TextFieldAutoSize.CENTER;
         this.flowTf.width = this.background2.width;
         this.flowTf.htmlText = LangUtil.get("FLOW_WEDDING_PANE_HUNYIN_LIUCHENG");
         this.flowTf.height = 20;
         addChild(this.flowTf);
         this.desc_1_box = new Box();
         this.desc_1_box.setSize(this.background2.width,this.background2.height);
         addChild(this.desc_1_box);
         this.desc_1 = new TextField();
         this.desc_1.mouseEnabled = this.desc_1.selectable = false;
         this.desc_1.wordWrap = this.desc_1.multiline = true;
         this.desc_1.width = this.background2.width;
         this.desc_1.filters = BaseUtil.getGlowFilter();
         this.desc_1.htmlText = LangUtil.get("FLOW_WEDDING_PANE_DESC_1");
         this.desc_1.height = this.desc_1.textHeight + 6;
         this.desc_1_box.addContentChild(this.desc_1);
         this.hunhou_shenghuoTf = BaseUtil.getLabel("",16748800,true);
         this.hunhou_shenghuoTf.adjustContent = false;
         this.hunhou_shenghuoTf.align = TextFieldAutoSize.CENTER;
         this.hunhou_shenghuoTf.width = this.background2.width;
         this.hunhou_shenghuoTf.htmlText = LangUtil.get("FLOW_WEDDING_PANE_HUNHOU_SHENGHUO");
         this.hunhou_shenghuoTf.height = 20;
         addChild(this.hunhou_shenghuoTf);
         this.desc_2_box = new Box();
         this.desc_2_box.setSize(this.background3.width,this.background3.height);
         addChild(this.desc_2_box);
         _loc1_ = new TextFormat();
         _loc1_.font = LangUtil.get("COMMON_FONT");
         _loc1_.leading = 4;
         this.desc_2 = new TextField();
         this.desc_2.mouseEnabled = this.desc_2.selectable = false;
         this.desc_2.wordWrap = this.desc_2.multiline = true;
         this.desc_2.width = this.background3.width;
         this.desc_2.filters = BaseUtil.getGlowFilter();
         this.desc_2.setTextFormat(_loc1_);
         this.desc_2.defaultTextFormat = _loc1_;
         this.desc_2.htmlText = LangUtil.get("FLOW_WEDDING_PANE_DESC_2");
         this.desc_2.height = this.desc_2.textHeight + 6;
         this.desc_2_box.addContentChild(this.desc_2);
      }
      
      private function dolayout() : void
      {
         this.flowTf.x = 0;
         this.flowTf.y = 2;
         this.background2.x = this.flowTf.x;
         this.background2.y = this.flowTf.y + this.flowTf.height + 3;
         this.desc_1_box.x = this.background2.x + 5;
         this.desc_1_box.y = this.background2.y + 5;
         this.hunhou_shenghuoTf.x = this.background2.x;
         this.hunhou_shenghuoTf.y = this.background2.y + this.background2.height;
         this.background3.x = this.background2.x;
         this.background3.y = this.hunhou_shenghuoTf.y + this.hunhou_shenghuoTf.height;
         this.desc_2_box.x = this.background3.x + 5;
         this.desc_2_box.y = this.background3.y + 5;
      }
   }
}

