package com.mxw.uifl.controls.huodong.kuafuchongzhi
{
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.kuafucharge.ItemInfo;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.controls.component.LeafBorder;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   
   public class PrizeCell extends Sprite
   {
      
      private var _bg:LeafBorder;
      
      private var _cells:Array;
      
      private var _LingJiangBtn:MButton3;
      
      private var _selfRankLabel:MGlowLabel;
      
      private var _cellSp:Sprite;
      
      public function PrizeCell()
      {
         super();
         this._bg = new LeafBorder(0);
         this._bg.y = 20;
         addChild(this._bg);
         this._selfRankLabel = new MGlowLabel();
         this._selfRankLabel.adjustContent = false;
         this._selfRankLabel.setSize(this._bg.width,25);
         this._selfRankLabel.setPosition(0,this._bg.y + 5);
         this._selfRankLabel.align = "center";
         this._selfRankLabel.color = UIConfig.UI_WHITE;
         addChild(this._selfRankLabel);
         this._cellSp = new Sprite();
         this._cellSp.x = this._selfRankLabel.x;
         this._cellSp.y = this._selfRankLabel.y + this._selfRankLabel.height;
         addChild(this._cellSp);
         this._LingJiangBtn = new MButtonF();
         this._LingJiangBtn.width = UIConfig.btn_width_four;
         this._LingJiangBtn.text = LangUtil.get("OLDPLAYER_QIANDAO_BTN");
         this._LingJiangBtn.addEventListener(MouseEvent.CLICK,this.lingQuHandler);
         this._LingJiangBtn.x = (this._bg.width - this._LingJiangBtn.width) / 2;
         this._LingJiangBtn.y = this._bg.height - UIConfig.CONTENT_GAP - 5;
         addChild(this._LingJiangBtn);
      }
      
      public function destroy() : void
      {
         this.removeCell();
         this._LingJiangBtn.removeEventListener(MouseEvent.CLICK,this.lingQuHandler);
         while(this.numChildren > 0)
         {
            removeChildAt(0);
         }
      }
      
      public function setSize(param1:Number, param2:Number) : void
      {
         this._bg.setSize(param1,param2);
         this.drawLayout();
      }
      
      private function removeCell() : void
      {
         var _loc1_:ChargePrizeItemCell = null;
         for each(_loc1_ in this._cells)
         {
            _loc1_.removeData();
            this._cellSp.removeChild(_loc1_);
         }
      }
      
      private function drawLayout() : void
      {
         this._selfRankLabel.setSize(this._bg.width,25);
         this._LingJiangBtn.x = (this._bg.width - this._LingJiangBtn.width) / 2;
         this._LingJiangBtn.y = this._bg.height - UIConfig.CONTENT_GAP - 5;
         this._cellSp.x = (this._bg.width - this._cellSp.width) / 2;
      }
      
      private function lingQuHandler(param1:MouseEvent) : void
      {
      }
      
      public function showItemView(param1:int, param2:Array) : void
      {
         var _loc3_:int = 0;
         var _loc6_:ItemInfo = null;
         var _loc7_:ItemData = null;
         var _loc8_:ChargePrizeItemCell = null;
         this.removeCell();
         this._cells = [];
         _loc3_ = 0;
         var _loc4_:int = 0;
         var _loc5_:uint = 0;
         while(_loc5_ < param2.length)
         {
            _loc6_ = param2[_loc5_];
            _loc7_ = ItemFactory.createSingleItem(_loc6_.itemid);
            _loc7_.count = _loc6_.count;
            _loc7_.canTrade = false;
            _loc8_ = new ChargePrizeItemCell(param1);
            _loc8_.setCellValue(_loc7_);
            _loc8_.setPic();
            _loc8_.x = (_loc8_.width + 50) * _loc3_;
            _loc8_.y = (_loc8_.height + 30) * _loc4_;
            this._cellSp.addChild(_loc8_);
            this._cells.push(_loc8_);
            _loc3_ += 1;
            if(_loc3_ > 2)
            {
               _loc3_ = 0;
               _loc4_ += 1;
            }
            _loc5_++;
         }
      }
      
      public function setInfo(param1:String, param2:String) : void
      {
         this._bg.labelText = param1;
         this._selfRankLabel.text = param2;
      }
   }
}

