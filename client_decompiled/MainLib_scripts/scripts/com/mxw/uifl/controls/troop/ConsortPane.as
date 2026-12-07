package com.mxw.uifl.controls.troop
{
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.controls.char.CharPane;
   import com.mxw.uifl.controls.spousal.WeddingWindowController;
   import com.mxw.uifl.controls.yiZhi.YiZhiManager;
   
   public class ConsortPane extends MWindow
   {
      
      private var consortCellPane:ConsortCellPane;
      
      private var flowWeddingPane:FlowWeddingPane;
      
      private var charPane:CharPane;
      
      public function ConsortPane()
      {
         super();
         this.creatUi();
      }
      
      public function updateUi() : void
      {
         if(WeddingWindowController.getInstance().isWedding)
         {
            if(this.flowWeddingPane)
            {
               removeChild(this.flowWeddingPane);
               this.flowWeddingPane = null;
            }
            if(this.charPane == null)
            {
               this.charPane = new CharPaneF();
               this.charPane.isMyself = false;
               this.charPane.pointInfoPane.updateUi();
               addChild(this.charPane);
            }
            if(ConsorPaneController.getInstance()._isOnline)
            {
               this.charPane.setData(ConsorPaneController.getInstance()._charData);
               this.charPane.equipPane.setData(ConsorPaneController.getInstance()._equippedItems);
               this.charPane.equipPane.setShenqiData(ConsorPaneController.getInstance()._shenqiItems);
               this.charPane.equipPane.setHunjieData(ConsorPaneController.getInstance()._hunjieItems);
               this.charPane.equipPane.setLingQiData(ConsorPaneController.getInstance()._lingQiitems);
               this.charPane.setSpouseCellText();
               this.charPane.pointInfoPane.setApInfoData(ConsorPaneController.getInstance()._apInfoData);
               this.updateYiZhiLi();
            }
         }
         else
         {
            if(this.charPane)
            {
               removeChild(this.charPane);
               this.charPane = null;
            }
            if(this.flowWeddingPane == null)
            {
               this.flowWeddingPane = new FlowWeddingPane();
               addChild(this.flowWeddingPane);
            }
         }
         if(this.consortCellPane)
         {
            this.consortCellPane.updateUi();
         }
         this.doLayout();
      }
      
      override public function get width() : Number
      {
         var _loc1_:int = 0;
         if(this.charPane)
         {
            _loc1_ = this.charPane.width;
         }
         else
         {
            _loc1_ = this.flowWeddingPane.width;
         }
         return int(_loc1_ + this.consortCellPane.width);
      }
      
      override public function get height() : Number
      {
         return 366;
      }
      
      public function setFuqiSkill(param1:Array) : void
      {
         this.consortCellPane.setFuqiSkill(param1);
      }
      
      public function setMsgData(param1:Array) : void
      {
         this.consortCellPane.setMsgData(param1);
      }
      
      public function setHunjieItemData(param1:Object) : void
      {
         this.consortCellPane.setHunjieItemData(param1);
      }
      
      public function addMsgToContentPane(param1:Object) : void
      {
         this.consortCellPane.addMsgToContentPane(param1);
      }
      
      public function removehunjieItemData() : void
      {
         this.consortCellPane.removehunjieItemData();
      }
      
      public function setHunjieAbility(param1:Array) : void
      {
         this.consortCellPane.setHunjieAbility(param1);
      }
      
      private function doLayout() : void
      {
         var _loc1_:int = 0;
         if(this.charPane)
         {
            _loc1_ = this.charPane.x + this.charPane.width;
         }
         else
         {
            _loc1_ = this.flowWeddingPane.x + this.flowWeddingPane.width;
         }
         this.consortCellPane.x = _loc1_;
      }
      
      public function removeMsgDataAll() : void
      {
         this.consortCellPane.removeMsgDataAll();
      }
      
      public function updateSingleData(param1:Object) : void
      {
         this.consortCellPane.updateSingleData(param1);
      }
      
      private function creatUi() : void
      {
         this.consortCellPane = new ConsortCellPane();
         addChild(this.consortCellPane);
         this.updateUi();
         this.doLayout();
      }
      
      private function updateYiZhiLi() : void
      {
         var _loc1_:int = 0;
         var _loc2_:String = null;
         if(ConsorPaneController.getInstance()._charData)
         {
            _loc1_ = YiZhiManager.getInstance().caculateYiZhiLi(ConsorPaneController.getInstance()._charData.spiritList);
            _loc2_ = YiZhiManager.getInstance().getYiZhiPropToopTioInfo(ConsorPaneController.getInstance()._charData.spiritList,_loc1_);
            this.charPane.setYiZhiData(_loc1_,_loc2_);
         }
      }
   }
}

